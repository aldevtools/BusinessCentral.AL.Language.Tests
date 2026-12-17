// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 84900-84912 in XRecOpBufferObjects.al (log, subscribers, helper, tables
//   Row, Inner and Multi, their table extensions). Setup: Initialize() empties the three tables and the log.
// Probe (al-runner issue 10170, pull request 10173, review round 3: HIGH 1 to 7 and MED 1). Observed in a standalone app on BC 27.5,
//   28.5 and 29.0: every test gave the same values on the three versions (on 27.5 the local test run reports at most 500 tests; the
//   last 130 were observed in a second standalone app). The error text of Copy(Other, true) is the same on the three versions.
// Every site logs "site r=<Rec> x=<xRec>" in firing order, fields K/FldA/FldB/FldC (and the view, f=). Sites: T.* table trigger,
//   E.* table extension trigger (BI before Insert, I OnInsert, AI after Insert; the same for D and R), S.AR the Rename event
//   subscriber (after), P.X a table procedure on Rec that reads xRec, REC the test's record variable, DB the stored rows, AFTER
//   the Variant, RecordRef or FieldRef kept at an earlier site, read after the operation. An action is armed per site by the
//   test name: the last part of a name (VWrit, Init, Filter, ProcC, VarC, sMk, CopyO0, ...) is the action written at that site.
// Facts (the xRec of one Insert, Delete or Rename is one buffer):
//   - G1_*: a Variant, RecordRef or FieldRef taken from xRec is a copy of the buffer at that moment, written fields included
//     (VWrit, RWrit, FWrit). A later write does not reach it (VThenW, RThenW, FThenW). It keeps its values at every later site and
//     after the operation, for Insert, Delete and Rename, stored and temporary records.
//   - G2_*: every action on the xRec of the first row of DeleteAll gives what Delete(true) gives, for stored and temporary records.
//     Rows two and three of the DeleteAll get a new buffer; a view written on xRec in the first row stays for the next row (the
//     view of Rec for a stored record, the view of xRec for a temporary one).
//   - G3_*: getters (FilterGroup(), MarkedOnly(), Ascending(), GetView, GetFilter, HasFilter, Mark(), CurrentKey) change nothing.
//     Setters (SetRange, SetFilter, SetCurrentKey, Reset, FilterGroup(n), MarkedOnly(true), Ascending(false), SetView, SetRecFilter,
//     CopyFilter into xRec, CopyFilters(Other)) change the view: on a stored record the view of Rec and xRec is one view and the
//     effect stays in the caller's variable after Insert and Delete; on a temporary record only xRec changes. Rename: the view write
//     holds at the later Rename sites; a view write at an After site also reaches Rec. ChangeCompany and CopyFilter from xRec change
//     nothing. Mark(true) marks Rec too for a stored Insert and Delete, only xRec for a temporary Insert, only xRec for a stored
//     Rename (its MarkedOnly view is shared). ClearMarks shows no effect.
//   - G4_*: Get on xRec: a hit loads the row and keeps it for every later site, a miss changes nothing; an inner Insert on another
//     table in a trigger does not change the buffer.
//   - G5_*: Rename with a blank or a filtered caller view: a table procedure, a by-var codeunit or a direct write at the After sites
//     (E.AR, S.AR) shows at the later sites and reaches Rec and the caller's variable.
//   - G6_*: Init, SetRange and field writes through a table procedure on Rec or a codeunit that got xRec by var behave like the
//     direct write, at every site of Insert, Delete and Rename.
//   - G7_*: Copy into xRec: Copy(Rec) and Copy(Other), Other a temporary record with 0, 1 or 3 rows (CopyO0, CopyO1, CopyO3) or a
//     stored record (CopyS), take the whole buffer of the source's current record, view too; Count stays on the table of Rec. With
//     ShareTable = true (CopyT0, CopyT1, CopyT3 with a temporary Other) and a temporary xRec, xRec is attached to the table of
//     Other, so Count shows Other's rows. Copy(Other, true) raises "The COPY function can only be used with the shareTable
//     argument set to true if both records are temporary." (error code Argument) when xRec or the source is stored.
//   - G8_*: a table with four table extensions of one app (code in three): the table trigger's write and extension A's write
//     reach extensions C and D; the Variant read inside the trigger agrees.
// Not measured: Modify; page triggers; table extensions of several apps; Base Application tables; the xRec of a Validate (corpus
//   xrec-whole Validate tests); a RecordRef opened on the table and written through it.
// BC versions: 27, 28, 29
codeunit 84912 "REC XOpBuf Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "REC XOpBuf Log";
        Subs: Codeunit "REC XOpBuf Subs";
        Bound: Boolean;

    local procedure Initialize()
    var
        Row: Record "REC XOpBuf Row";
        Inn: Record "REC XOpBuf Inner";
        Mu: Record "REC XOpBuf Multi";
    begin
        if not Bound then
            Bound := BindSubscription(Subs);
        Row.DeleteAll(false);
        Inn.DeleteAll(false);
        Mu.DeleteAll(false);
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

    local procedure Stored()
    var
        P: Record "REC XOpBuf Row";
    begin
        Log.AddText('DB count=' + Format(P.Count()));
        if P.FindSet() then
            repeat
                Log.AddText('DB ' + Log.Fmt(P));
            until P.Next() = 0;
    end;

    local procedure StoredTmp(var R: Record "REC XOpBuf Row" temporary)
    var
        P: Record "REC XOpBuf Row" temporary;
    begin
        P.Copy(R, true);
        P.Reset();
        Log.AddText('DB count=' + Format(P.Count()));
        if P.FindSet() then
            repeat
                Log.AddText('DB ' + Log.Fmt(P));
            until P.Next() = 0;
    end;

    local procedure SeedRow(var R: Record "REC XOpBuf Row"; KeyV: Code[10])
    begin
        R.Init();
        R.K := KeyV;
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        R.Insert(false);
    end;

    local procedure Seed(var R: Record "REC XOpBuf Row")
    begin
        SeedRow(R, 'A');
    end;

    local procedure SeedOther()
    var
        S: Record "REC XOpBuf Row";
    begin
        SeedRow(S, 'S');
        S.FldA := 'SA';
        S.FldC := 'SC';
        S.Modify(false);
    end;

    [Test]
    procedure G1_Ins_TI_VOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'VOrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ kept.V K=A C=NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.I kept.V K=A C=NC');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.AI kept.V K=A C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.V K=A C=NC');
        Observer.Expect('12', 'AFTER kept.V K=A C=NC');
        Observer.Expect('13', 'DB count=2');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Expect('15', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EBI_VOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'VOrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ kept.V K=A C=NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'T.I kept.V K=A C=NC');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.I kept.V K=A C=NC');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'E.AI kept.V K=A C=NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.V K=A C=NC');
        Observer.Expect('13', 'AFTER kept.V K=A C=NC');
        Observer.Expect('14', 'DB count=2');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Expect('16', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EAI_VOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'VOrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ kept.V K=A C=NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.V K=A C=NC');
        Observer.Expect('10', 'AFTER kept.V K=A C=NC');
        Observer.Expect('11', 'DB count=2');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_TI_VOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'VOrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ kept.V K=A C=NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.I kept.V K=A C=NC');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.AI kept.V K=A C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.V K=A C=NC');
        Observer.Expect('12', 'AFTER kept.V K=A C=NC');
        Observer.Expect('13', 'DB count=1');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EBI_VOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'VOrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ kept.V K=A C=NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'T.I kept.V K=A C=NC');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.I kept.V K=A C=NC');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'E.AI kept.V K=A C=NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.V K=A C=NC');
        Observer.Expect('13', 'AFTER kept.V K=A C=NC');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EAI_VOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'VOrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ kept.V K=A C=NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.V K=A C=NC');
        Observer.Expect('10', 'AFTER kept.V K=A C=NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_TD_VOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'VOrig');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ kept.V K=A C=NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.D kept.V K=A C=NC');
        Observer.Expect('7', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.AD kept.V K=A C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'AFTER kept.V K=A C=NC');
        Observer.Expect('11', 'DB count=3');
        Observer.Expect('12', 'DB B|NA|1|NC');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_ED_VOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'VOrig');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ kept.V K=A C=NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.AD kept.V K=A C=NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'AFTER kept.V K=A C=NC');
        Observer.Expect('10', 'DB count=3');
        Observer.Expect('11', 'DB B|NA|1|NC');
        Observer.Expect('12', 'DB C|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_TR_VOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.R', 'VOrig');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ kept.V K=A C=NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.R kept.V K=A C=NC');
        Observer.Expect('7', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.AR kept.V K=A C=NC');
        Observer.Expect('9', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'S.AR kept.V K=A C=NC');
        Observer.Expect('11', 'REC A9|NA|1|NC');
        Observer.Expect('12', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('13', 'P.X kept.V K=A C=NC');
        Observer.Expect('14', 'AFTER kept.V K=A C=NC');
        Observer.Expect('15', 'DB count=1');
        Observer.Expect('16', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_ER_VOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'VOrig');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ kept.V K=A C=NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.AR kept.V K=A C=NC');
        Observer.Expect('8', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'S.AR kept.V K=A C=NC');
        Observer.Expect('10', 'REC A9|NA|1|NC');
        Observer.Expect('11', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('12', 'P.X kept.V K=A C=NC');
        Observer.Expect('13', 'AFTER kept.V K=A C=NC');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_TI_VWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'VWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.I+ kept.V K=A C=TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.I kept.V K=A C=TW');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI kept.V K=A C=TW');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.V K=A C=TW');
        Observer.Expect('12', 'AFTER kept.V K=A C=TW');
        Observer.Expect('13', 'DB count=2');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Expect('15', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EBI_VWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'VWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'E.BI+ kept.V K=A C=TW');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'T.I kept.V K=A C=TW');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I kept.V K=A C=TW');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI kept.V K=A C=TW');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.V K=A C=TW');
        Observer.Expect('13', 'AFTER kept.V K=A C=TW');
        Observer.Expect('14', 'DB count=2');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Expect('16', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EAI_VWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'VWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI+ kept.V K=A C=TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.V K=A C=TW');
        Observer.Expect('10', 'AFTER kept.V K=A C=TW');
        Observer.Expect('11', 'DB count=2');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_TI_VWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'VWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.I+ kept.V K=A C=TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.I kept.V K=A C=TW');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI kept.V K=A C=TW');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.V K=A C=TW');
        Observer.Expect('12', 'AFTER kept.V K=A C=TW');
        Observer.Expect('13', 'DB count=1');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EBI_VWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'VWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'E.BI+ kept.V K=A C=TW');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'T.I kept.V K=A C=TW');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I kept.V K=A C=TW');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI kept.V K=A C=TW');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.V K=A C=TW');
        Observer.Expect('13', 'AFTER kept.V K=A C=TW');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EAI_VWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'VWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI+ kept.V K=A C=TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.V K=A C=TW');
        Observer.Expect('10', 'AFTER kept.V K=A C=TW');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_TD_VWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'VWrit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.D+ kept.V K=A C=TW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.D kept.V K=A C=TW');
        Observer.Expect('7', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AD kept.V K=A C=TW');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'AFTER kept.V K=A C=TW');
        Observer.Expect('11', 'DB count=3');
        Observer.Expect('12', 'DB B|NA|1|NC');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_ED_VWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'VWrit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.D+ kept.V K=A C=TW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.AD kept.V K=A C=TW');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'AFTER kept.V K=A C=TW');
        Observer.Expect('10', 'DB count=3');
        Observer.Expect('11', 'DB B|NA|1|NC');
        Observer.Expect('12', 'DB C|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_TR_VWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.R', 'VWrit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.R+ kept.V K=A C=TW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.R kept.V K=A C=TW');
        Observer.Expect('7', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AR kept.V K=A C=TW');
        Observer.Expect('9', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'S.AR kept.V K=A C=TW');
        Observer.Expect('11', 'REC A9|NA|1|NC');
        Observer.Expect('12', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('13', 'P.X kept.V K=A C=TW');
        Observer.Expect('14', 'AFTER kept.V K=A C=TW');
        Observer.Expect('15', 'DB count=1');
        Observer.Expect('16', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_ER_VWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'VWrit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.R+ kept.V K=A C=TW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.AR kept.V K=A C=TW');
        Observer.Expect('8', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'S.AR kept.V K=A C=TW');
        Observer.Expect('10', 'REC A9|NA|1|NC');
        Observer.Expect('11', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('12', 'P.X kept.V K=A C=TW');
        Observer.Expect('13', 'AFTER kept.V K=A C=TW');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_TI_VThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'VThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.I+ kept.V K=A C=NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.I kept.V K=A C=NC');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI kept.V K=A C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.V K=A C=NC');
        Observer.Expect('12', 'AFTER kept.V K=A C=NC');
        Observer.Expect('13', 'DB count=2');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Expect('15', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EBI_VThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'VThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'E.BI+ kept.V K=A C=NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'T.I kept.V K=A C=NC');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I kept.V K=A C=NC');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI kept.V K=A C=NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.V K=A C=NC');
        Observer.Expect('13', 'AFTER kept.V K=A C=NC');
        Observer.Expect('14', 'DB count=2');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Expect('16', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EAI_VThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'VThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI+ kept.V K=A C=NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.V K=A C=NC');
        Observer.Expect('10', 'AFTER kept.V K=A C=NC');
        Observer.Expect('11', 'DB count=2');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_TI_VThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'VThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.I+ kept.V K=A C=NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.I kept.V K=A C=NC');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI kept.V K=A C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.V K=A C=NC');
        Observer.Expect('12', 'AFTER kept.V K=A C=NC');
        Observer.Expect('13', 'DB count=1');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EBI_VThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'VThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'E.BI+ kept.V K=A C=NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'T.I kept.V K=A C=NC');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I kept.V K=A C=NC');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI kept.V K=A C=NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.V K=A C=NC');
        Observer.Expect('13', 'AFTER kept.V K=A C=NC');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EAI_VThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'VThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI+ kept.V K=A C=NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.V K=A C=NC');
        Observer.Expect('10', 'AFTER kept.V K=A C=NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_TD_VThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'VThenW');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.D+ kept.V K=A C=NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.D kept.V K=A C=NC');
        Observer.Expect('7', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AD kept.V K=A C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'AFTER kept.V K=A C=NC');
        Observer.Expect('11', 'DB count=3');
        Observer.Expect('12', 'DB B|NA|1|NC');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_ED_VThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'VThenW');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.D+ kept.V K=A C=NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.AD kept.V K=A C=NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'AFTER kept.V K=A C=NC');
        Observer.Expect('10', 'DB count=3');
        Observer.Expect('11', 'DB B|NA|1|NC');
        Observer.Expect('12', 'DB C|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_TR_VThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.R', 'VThenW');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.R+ kept.V K=A C=NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.R kept.V K=A C=NC');
        Observer.Expect('7', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AR kept.V K=A C=NC');
        Observer.Expect('9', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'S.AR kept.V K=A C=NC');
        Observer.Expect('11', 'REC A9|NA|1|NC');
        Observer.Expect('12', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('13', 'P.X kept.V K=A C=NC');
        Observer.Expect('14', 'AFTER kept.V K=A C=NC');
        Observer.Expect('15', 'DB count=1');
        Observer.Expect('16', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_ER_VThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'VThenW');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.R+ kept.V K=A C=NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.AR kept.V K=A C=NC');
        Observer.Expect('8', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'S.AR kept.V K=A C=NC');
        Observer.Expect('10', 'REC A9|NA|1|NC');
        Observer.Expect('11', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('12', 'P.X kept.V K=A C=NC');
        Observer.Expect('13', 'AFTER kept.V K=A C=NC');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_TI_ROrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'ROrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ kept.R K=A C=NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.I kept.R K=A C=NC');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.AI kept.R K=A C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.R K=A C=NC');
        Observer.Expect('12', 'AFTER kept.R K=A C=NC');
        Observer.Expect('13', 'DB count=2');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Expect('15', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EBI_ROrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'ROrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ kept.R K=A C=NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'T.I kept.R K=A C=NC');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.I kept.R K=A C=NC');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'E.AI kept.R K=A C=NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.R K=A C=NC');
        Observer.Expect('13', 'AFTER kept.R K=A C=NC');
        Observer.Expect('14', 'DB count=2');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Expect('16', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EAI_ROrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'ROrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ kept.R K=A C=NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.R K=A C=NC');
        Observer.Expect('10', 'AFTER kept.R K=A C=NC');
        Observer.Expect('11', 'DB count=2');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_TI_ROrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'ROrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ kept.R K=A C=NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.I kept.R K=A C=NC');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.AI kept.R K=A C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.R K=A C=NC');
        Observer.Expect('12', 'AFTER kept.R K=A C=NC');
        Observer.Expect('13', 'DB count=1');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EBI_ROrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'ROrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ kept.R K=A C=NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'T.I kept.R K=A C=NC');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.I kept.R K=A C=NC');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'E.AI kept.R K=A C=NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.R K=A C=NC');
        Observer.Expect('13', 'AFTER kept.R K=A C=NC');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EAI_ROrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'ROrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ kept.R K=A C=NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.R K=A C=NC');
        Observer.Expect('10', 'AFTER kept.R K=A C=NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_TD_ROrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'ROrig');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ kept.R K=A C=NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.D kept.R K=A C=NC');
        Observer.Expect('7', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.AD kept.R K=A C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'AFTER kept.R K=A C=NC');
        Observer.Expect('11', 'DB count=3');
        Observer.Expect('12', 'DB B|NA|1|NC');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_ED_ROrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'ROrig');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ kept.R K=A C=NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.AD kept.R K=A C=NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'AFTER kept.R K=A C=NC');
        Observer.Expect('10', 'DB count=3');
        Observer.Expect('11', 'DB B|NA|1|NC');
        Observer.Expect('12', 'DB C|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_TR_ROrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.R', 'ROrig');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ kept.R K=A C=NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.R kept.R K=A C=NC');
        Observer.Expect('7', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.AR kept.R K=A C=NC');
        Observer.Expect('9', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'S.AR kept.R K=A C=NC');
        Observer.Expect('11', 'REC A9|NA|1|NC');
        Observer.Expect('12', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('13', 'P.X kept.R K=A C=NC');
        Observer.Expect('14', 'AFTER kept.R K=A C=NC');
        Observer.Expect('15', 'DB count=1');
        Observer.Expect('16', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_ER_ROrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'ROrig');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ kept.R K=A C=NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.AR kept.R K=A C=NC');
        Observer.Expect('8', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'S.AR kept.R K=A C=NC');
        Observer.Expect('10', 'REC A9|NA|1|NC');
        Observer.Expect('11', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('12', 'P.X kept.R K=A C=NC');
        Observer.Expect('13', 'AFTER kept.R K=A C=NC');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_TI_RWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'RWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.I+ kept.R K=A C=TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.I kept.R K=A C=TW');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI kept.R K=A C=TW');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.R K=A C=TW');
        Observer.Expect('12', 'AFTER kept.R K=A C=TW');
        Observer.Expect('13', 'DB count=2');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Expect('15', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EBI_RWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'RWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'E.BI+ kept.R K=A C=TW');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'T.I kept.R K=A C=TW');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I kept.R K=A C=TW');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI kept.R K=A C=TW');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.R K=A C=TW');
        Observer.Expect('13', 'AFTER kept.R K=A C=TW');
        Observer.Expect('14', 'DB count=2');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Expect('16', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EAI_RWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'RWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI+ kept.R K=A C=TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.R K=A C=TW');
        Observer.Expect('10', 'AFTER kept.R K=A C=TW');
        Observer.Expect('11', 'DB count=2');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_TI_RWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'RWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.I+ kept.R K=A C=TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.I kept.R K=A C=TW');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI kept.R K=A C=TW');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.R K=A C=TW');
        Observer.Expect('12', 'AFTER kept.R K=A C=TW');
        Observer.Expect('13', 'DB count=1');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EBI_RWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'RWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'E.BI+ kept.R K=A C=TW');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'T.I kept.R K=A C=TW');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I kept.R K=A C=TW');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI kept.R K=A C=TW');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.R K=A C=TW');
        Observer.Expect('13', 'AFTER kept.R K=A C=TW');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EAI_RWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'RWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI+ kept.R K=A C=TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.R K=A C=TW');
        Observer.Expect('10', 'AFTER kept.R K=A C=TW');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_TD_RWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'RWrit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.D+ kept.R K=A C=TW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.D kept.R K=A C=TW');
        Observer.Expect('7', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AD kept.R K=A C=TW');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'AFTER kept.R K=A C=TW');
        Observer.Expect('11', 'DB count=3');
        Observer.Expect('12', 'DB B|NA|1|NC');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_ED_RWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'RWrit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.D+ kept.R K=A C=TW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.AD kept.R K=A C=TW');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'AFTER kept.R K=A C=TW');
        Observer.Expect('10', 'DB count=3');
        Observer.Expect('11', 'DB B|NA|1|NC');
        Observer.Expect('12', 'DB C|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_TR_RWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.R', 'RWrit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.R+ kept.R K=A C=TW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.R kept.R K=A C=TW');
        Observer.Expect('7', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AR kept.R K=A C=TW');
        Observer.Expect('9', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'S.AR kept.R K=A C=TW');
        Observer.Expect('11', 'REC A9|NA|1|NC');
        Observer.Expect('12', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('13', 'P.X kept.R K=A C=TW');
        Observer.Expect('14', 'AFTER kept.R K=A C=TW');
        Observer.Expect('15', 'DB count=1');
        Observer.Expect('16', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_ER_RWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'RWrit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.R+ kept.R K=A C=TW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.AR kept.R K=A C=TW');
        Observer.Expect('8', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'S.AR kept.R K=A C=TW');
        Observer.Expect('10', 'REC A9|NA|1|NC');
        Observer.Expect('11', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('12', 'P.X kept.R K=A C=TW');
        Observer.Expect('13', 'AFTER kept.R K=A C=TW');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_TI_RThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'RThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.I+ kept.R K=A C=NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.I kept.R K=A C=NC');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI kept.R K=A C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.R K=A C=NC');
        Observer.Expect('12', 'AFTER kept.R K=A C=NC');
        Observer.Expect('13', 'DB count=2');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Expect('15', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EBI_RThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'RThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'E.BI+ kept.R K=A C=NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'T.I kept.R K=A C=NC');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I kept.R K=A C=NC');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI kept.R K=A C=NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.R K=A C=NC');
        Observer.Expect('13', 'AFTER kept.R K=A C=NC');
        Observer.Expect('14', 'DB count=2');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Expect('16', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EAI_RThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'RThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI+ kept.R K=A C=NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.R K=A C=NC');
        Observer.Expect('10', 'AFTER kept.R K=A C=NC');
        Observer.Expect('11', 'DB count=2');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_TI_RThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'RThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.I+ kept.R K=A C=NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.I kept.R K=A C=NC');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI kept.R K=A C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.R K=A C=NC');
        Observer.Expect('12', 'AFTER kept.R K=A C=NC');
        Observer.Expect('13', 'DB count=1');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EBI_RThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'RThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'E.BI+ kept.R K=A C=NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'T.I kept.R K=A C=NC');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I kept.R K=A C=NC');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI kept.R K=A C=NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.R K=A C=NC');
        Observer.Expect('13', 'AFTER kept.R K=A C=NC');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EAI_RThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'RThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI+ kept.R K=A C=NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.R K=A C=NC');
        Observer.Expect('10', 'AFTER kept.R K=A C=NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_TD_RThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'RThenW');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.D+ kept.R K=A C=NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.D kept.R K=A C=NC');
        Observer.Expect('7', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AD kept.R K=A C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'AFTER kept.R K=A C=NC');
        Observer.Expect('11', 'DB count=3');
        Observer.Expect('12', 'DB B|NA|1|NC');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_ED_RThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'RThenW');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.D+ kept.R K=A C=NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.AD kept.R K=A C=NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'AFTER kept.R K=A C=NC');
        Observer.Expect('10', 'DB count=3');
        Observer.Expect('11', 'DB B|NA|1|NC');
        Observer.Expect('12', 'DB C|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_TR_RThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.R', 'RThenW');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.R+ kept.R K=A C=NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.R kept.R K=A C=NC');
        Observer.Expect('7', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AR kept.R K=A C=NC');
        Observer.Expect('9', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'S.AR kept.R K=A C=NC');
        Observer.Expect('11', 'REC A9|NA|1|NC');
        Observer.Expect('12', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('13', 'P.X kept.R K=A C=NC');
        Observer.Expect('14', 'AFTER kept.R K=A C=NC');
        Observer.Expect('15', 'DB count=1');
        Observer.Expect('16', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_ER_RThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'RThenW');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.R+ kept.R K=A C=NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.AR kept.R K=A C=NC');
        Observer.Expect('8', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'S.AR kept.R K=A C=NC');
        Observer.Expect('10', 'REC A9|NA|1|NC');
        Observer.Expect('11', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('12', 'P.X kept.R K=A C=NC');
        Observer.Expect('13', 'AFTER kept.R K=A C=NC');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_TI_FOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'FOrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ kept.F C=NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.I kept.F C=NC');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.AI kept.F C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.F C=NC');
        Observer.Expect('12', 'AFTER kept.F C=NC');
        Observer.Expect('13', 'DB count=2');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Expect('15', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EBI_FOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'FOrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ kept.F C=NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'T.I kept.F C=NC');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.I kept.F C=NC');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'E.AI kept.F C=NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.F C=NC');
        Observer.Expect('13', 'AFTER kept.F C=NC');
        Observer.Expect('14', 'DB count=2');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Expect('16', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EAI_FOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'FOrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ kept.F C=NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.F C=NC');
        Observer.Expect('10', 'AFTER kept.F C=NC');
        Observer.Expect('11', 'DB count=2');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_TI_FOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'FOrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ kept.F C=NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.I kept.F C=NC');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.AI kept.F C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.F C=NC');
        Observer.Expect('12', 'AFTER kept.F C=NC');
        Observer.Expect('13', 'DB count=1');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EBI_FOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'FOrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.BI+ kept.F C=NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'T.I kept.F C=NC');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.I kept.F C=NC');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'E.AI kept.F C=NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.F C=NC');
        Observer.Expect('13', 'AFTER kept.F C=NC');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EAI_FOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'FOrig');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI+ kept.F C=NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.F C=NC');
        Observer.Expect('10', 'AFTER kept.F C=NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_TD_FOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'FOrig');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D+ kept.F C=NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.D kept.F C=NC');
        Observer.Expect('7', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.AD kept.F C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'AFTER kept.F C=NC');
        Observer.Expect('11', 'DB count=3');
        Observer.Expect('12', 'DB B|NA|1|NC');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_ED_FOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'FOrig');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ kept.F C=NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.AD kept.F C=NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'AFTER kept.F C=NC');
        Observer.Expect('10', 'DB count=3');
        Observer.Expect('11', 'DB B|NA|1|NC');
        Observer.Expect('12', 'DB C|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_TR_FOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.R', 'FOrig');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R+ kept.F C=NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.R kept.F C=NC');
        Observer.Expect('7', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.AR kept.F C=NC');
        Observer.Expect('9', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'S.AR kept.F C=NC');
        Observer.Expect('11', 'REC A9|NA|1|NC');
        Observer.Expect('12', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('13', 'P.X kept.F C=NC');
        Observer.Expect('14', 'AFTER kept.F C=NC');
        Observer.Expect('15', 'DB count=1');
        Observer.Expect('16', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_ER_FOrig()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'FOrig');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ kept.F C=NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.AR kept.F C=NC');
        Observer.Expect('8', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'S.AR kept.F C=NC');
        Observer.Expect('10', 'REC A9|NA|1|NC');
        Observer.Expect('11', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('12', 'P.X kept.F C=NC');
        Observer.Expect('13', 'AFTER kept.F C=NC');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_TI_FWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'FWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.I+ kept.F C=TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.I kept.F C=TW');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI kept.F C=TW');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.F C=TW');
        Observer.Expect('12', 'AFTER kept.F C=TW');
        Observer.Expect('13', 'DB count=2');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Expect('15', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EBI_FWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'FWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'E.BI+ kept.F C=TW');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'T.I kept.F C=TW');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I kept.F C=TW');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI kept.F C=TW');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.F C=TW');
        Observer.Expect('13', 'AFTER kept.F C=TW');
        Observer.Expect('14', 'DB count=2');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Expect('16', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EAI_FWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'FWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI+ kept.F C=TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.F C=TW');
        Observer.Expect('10', 'AFTER kept.F C=TW');
        Observer.Expect('11', 'DB count=2');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_TI_FWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'FWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.I+ kept.F C=TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.I kept.F C=TW');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI kept.F C=TW');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.F C=TW');
        Observer.Expect('12', 'AFTER kept.F C=TW');
        Observer.Expect('13', 'DB count=1');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EBI_FWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'FWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'E.BI+ kept.F C=TW');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'T.I kept.F C=TW');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I kept.F C=TW');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI kept.F C=TW');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.F C=TW');
        Observer.Expect('13', 'AFTER kept.F C=TW');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EAI_FWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'FWrit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI+ kept.F C=TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.F C=TW');
        Observer.Expect('10', 'AFTER kept.F C=TW');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_TD_FWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'FWrit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.D+ kept.F C=TW');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.D kept.F C=TW');
        Observer.Expect('7', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AD kept.F C=TW');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'AFTER kept.F C=TW');
        Observer.Expect('11', 'DB count=3');
        Observer.Expect('12', 'DB B|NA|1|NC');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_ED_FWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'FWrit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.D+ kept.F C=TW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.AD kept.F C=TW');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'AFTER kept.F C=TW');
        Observer.Expect('10', 'DB count=3');
        Observer.Expect('11', 'DB B|NA|1|NC');
        Observer.Expect('12', 'DB C|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_TR_FWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.R', 'FWrit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.R+ kept.F C=TW');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.R kept.F C=TW');
        Observer.Expect('7', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AR kept.F C=TW');
        Observer.Expect('9', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'S.AR kept.F C=TW');
        Observer.Expect('11', 'REC A9|NA|1|NC');
        Observer.Expect('12', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('13', 'P.X kept.F C=TW');
        Observer.Expect('14', 'AFTER kept.F C=TW');
        Observer.Expect('15', 'DB count=1');
        Observer.Expect('16', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_ER_FWrit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'FWrit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.R+ kept.F C=TW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.AR kept.F C=TW');
        Observer.Expect('8', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'S.AR kept.F C=TW');
        Observer.Expect('10', 'REC A9|NA|1|NC');
        Observer.Expect('11', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('12', 'P.X kept.F C=TW');
        Observer.Expect('13', 'AFTER kept.F C=TW');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_TI_FThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'FThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.I+ kept.F C=NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.I kept.F C=NC');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI kept.F C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.F C=NC');
        Observer.Expect('12', 'AFTER kept.F C=NC');
        Observer.Expect('13', 'DB count=2');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Expect('15', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EBI_FThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'FThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'E.BI+ kept.F C=NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'T.I kept.F C=NC');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I kept.F C=NC');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI kept.F C=NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.F C=NC');
        Observer.Expect('13', 'AFTER kept.F C=NC');
        Observer.Expect('14', 'DB count=2');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Expect('16', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ins_EAI_FThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'FThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI+ kept.F C=NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.F C=NC');
        Observer.Expect('10', 'AFTER kept.F C=NC');
        Observer.Expect('11', 'DB count=2');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_TI_FThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'FThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.I+ kept.F C=NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.I kept.F C=NC');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI kept.F C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'P.X kept.F C=NC');
        Observer.Expect('12', 'AFTER kept.F C=NC');
        Observer.Expect('13', 'DB count=1');
        Observer.Expect('14', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EBI_FThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'FThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'E.BI+ kept.F C=NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'T.I kept.F C=NC');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I kept.F C=NC');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI kept.F C=NC');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'P.X kept.F C=NC');
        Observer.Expect('13', 'AFTER kept.F C=NC');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_InsTmp_EAI_FThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'FThenW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI+ kept.F C=NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'P.X kept.F C=NC');
        Observer.Expect('10', 'AFTER kept.F C=NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_TD_FThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'FThenW');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.D+ kept.F C=NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.D kept.F C=NC');
        Observer.Expect('7', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AD kept.F C=NC');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'AFTER kept.F C=NC');
        Observer.Expect('11', 'DB count=3');
        Observer.Expect('12', 'DB B|NA|1|NC');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Del_ED_FThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'FThenW');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.D+ kept.F C=NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.AD kept.F C=NC');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'AFTER kept.F C=NC');
        Observer.Expect('10', 'DB count=3');
        Observer.Expect('11', 'DB B|NA|1|NC');
        Observer.Expect('12', 'DB C|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_TR_FThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.R', 'FThenW');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'T.R+ kept.F C=NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.R kept.F C=NC');
        Observer.Expect('7', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AR kept.F C=NC');
        Observer.Expect('9', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'S.AR kept.F C=NC');
        Observer.Expect('11', 'REC A9|NA|1|NC');
        Observer.Expect('12', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('13', 'P.X kept.F C=NC');
        Observer.Expect('14', 'AFTER kept.F C=NC');
        Observer.Expect('15', 'DB count=1');
        Observer.Expect('16', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G1_Ren_ER_FThenW()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'FThenW');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.R+ kept.F C=NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.AR kept.F C=NC');
        Observer.Expect('8', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'S.AR kept.F C=NC');
        Observer.Expect('10', 'REC A9|NA|1|NC');
        Observer.Expect('11', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('12', 'P.X kept.F C=NC');
        Observer.Expect('13', 'AFTER kept.F C=NC');
        Observer.Expect('14', 'DB count=1');
        Observer.Expect('15', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_TD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_single_TD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=2');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_TD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'C');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'T.D+ r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'T.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('18', 'T.D+ r=S|SA|1|SC x=S|SA|1|TW');
        Observer.Expect('19', 'E.D r=S|SA|1|SC x=S|SA|1|TW');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC x=S|SA|1|TW');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_all_TD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'C');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'T.D+ r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('16', 'REC A|NA|1|NC');
        Observer.Expect('17', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_TD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('T.D', 'C');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=K: A..B');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=K: A..B');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=K: A..B');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=K: A..B');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_allf_TD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('T.D', 'C');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=K: A..B x=A|NA|1|TW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|TW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|TW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=K: A..B x=B|NA|1|TW');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|TW');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|TW');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_EBD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_single_EBD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=2');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_EBD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'C');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('8', 'T.D r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'E.BD+ r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('13', 'T.D r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'E.BD+ r=S|SA|1|SC x=S|SA|1|TW');
        Observer.Expect('18', 'T.D r=S|SA|1|SC x=S|SA|1|TW');
        Observer.Expect('19', 'E.D r=S|SA|1|SC x=S|SA|1|TW');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC x=S|SA|1|TW');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_all_EBD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'C');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('8', 'T.D r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'E.BD+ r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('13', 'T.D r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('16', 'REC A|NA|1|NC');
        Observer.Expect('17', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_EBD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.BD', 'C');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=K: A..B');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=K: A..B');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=K: A..B');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=K: A..B');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=K: A..B');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=K: A..B');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_allf_EBD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.BD', 'C');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A..B x=A|NA|1|TW');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|TW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|TW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|TW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=K: A..B x=B|NA|1|TW');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|TW');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|TW');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|TW');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_ED_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_ED_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'C');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'E.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('9', 'E.D+ r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'E.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('14', 'E.D+ r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'T.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('18', 'E.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('19', 'E.D+ r=S|SA|1|SC x=S|SA|1|TW');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC x=S|SA|1|TW');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_ED_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.D', 'C');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=K: A..B');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('9', 'E.D+ r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=K: A..B');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_EAD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AD', 'C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_EAD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AD', 'C');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'E.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('9', 'E.AD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('10', 'E.AD+ r=B|NA|1|NC x=B|NA|1|TW');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'E.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('14', 'E.AD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('15', 'E.AD+ r=C|NA|1|NC x=C|NA|1|TW');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'T.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('18', 'E.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('19', 'E.AD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('20', 'E.AD+ r=S|SA|1|SC x=S|SA|1|TW');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_EAD_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.AD', 'C');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('9', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('10', 'E.AD+ r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_TD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'Init');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_single_TD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'Init');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=2');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_TD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'Init');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC x=B||0|');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B||0|');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B||0|');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'T.D+ r=C|NA|1|NC x=C||0|');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C||0|');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C||0|');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'T.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('18', 'T.D+ r=S|SA|1|SC x=S||0|');
        Observer.Expect('19', 'E.D r=S|SA|1|SC x=S||0|');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC x=S||0|');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_all_TD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'Init');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC x=B||0|');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B||0|');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B||0|');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'T.D+ r=C|NA|1|NC x=C||0|');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C||0|');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C||0|');
        Observer.Expect('16', 'REC A|NA|1|NC');
        Observer.Expect('17', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_TD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('T.D', 'Init');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=K: A..B x=A||0| f=K: A..B');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A||0| f=K: A..B');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A||0| f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=K: A..B x=B||0| f=K: A..B');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B||0| f=K: A..B');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B||0| f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_allf_TD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('T.D', 'Init');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=K: A..B x=A||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A||0|');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=K: A..B x=B||0|');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B||0|');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B||0|');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_EBD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'Init');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_single_EBD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'Init');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=2');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_EBD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'Init');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC x=B||0|');
        Observer.Expect('8', 'T.D r=B|NA|1|NC x=B||0|');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B||0|');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B||0|');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'E.BD+ r=C|NA|1|NC x=C||0|');
        Observer.Expect('13', 'T.D r=C|NA|1|NC x=C||0|');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C||0|');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C||0|');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'E.BD+ r=S|SA|1|SC x=S||0|');
        Observer.Expect('18', 'T.D r=S|SA|1|SC x=S||0|');
        Observer.Expect('19', 'E.D r=S|SA|1|SC x=S||0|');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC x=S||0|');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_all_EBD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'Init');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC x=B||0|');
        Observer.Expect('8', 'T.D r=B|NA|1|NC x=B||0|');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B||0|');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B||0|');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'E.BD+ r=C|NA|1|NC x=C||0|');
        Observer.Expect('13', 'T.D r=C|NA|1|NC x=C||0|');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C||0|');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C||0|');
        Observer.Expect('16', 'REC A|NA|1|NC');
        Observer.Expect('17', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_EBD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.BD', 'Init');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A..B x=A||0| f=K: A..B');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A..B x=A||0| f=K: A..B');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A||0| f=K: A..B');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A||0| f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=K: A..B x=B||0| f=K: A..B');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=K: A..B x=B||0| f=K: A..B');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B||0| f=K: A..B');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B||0| f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_allf_EBD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.BD', 'Init');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A..B x=A||0|');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A..B x=A||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A||0|');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=K: A..B x=B||0|');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=K: A..B x=B||0|');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B||0|');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B||0|');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_ED_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'Init');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_ED_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'Init');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'E.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('9', 'E.D+ r=B|NA|1|NC x=B||0|');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B||0|');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'E.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('14', 'E.D+ r=C|NA|1|NC x=C||0|');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C||0|');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'T.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('18', 'E.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('19', 'E.D+ r=S|SA|1|SC x=S||0|');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC x=S||0|');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_ED_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.D', 'Init');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=K: A..B x=A||0| f=K: A..B');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A||0| f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('9', 'E.D+ r=B|NA|1|NC f=K: A..B x=B||0| f=K: A..B');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B||0| f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_EAD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AD', 'Init');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_EAD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AD', 'Init');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'E.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('9', 'E.AD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('10', 'E.AD+ r=B|NA|1|NC x=B||0|');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'E.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('14', 'E.AD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('15', 'E.AD+ r=C|NA|1|NC x=C||0|');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'T.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('18', 'E.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('19', 'E.AD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('20', 'E.AD+ r=S|SA|1|SC x=S||0|');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_EAD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.AD', 'Init');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC f=K: A..B x=A||0| f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('9', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('10', 'E.AD+ r=B|NA|1|NC f=K: A..B x=B||0| f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_TD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'Filter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_single_TD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'Filter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=2');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_TD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'Filter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'T.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('13', 'T.D+ r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('14', 'E.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('17', 'T.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('18', 'T.D+ r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('19', 'E.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_all_TD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'Filter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('13', 'T.D+ r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('16', 'REC A|NA|1|NC');
        Observer.Expect('17', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_TD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('T.D', 'Filter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_allf_TD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('T.D', 'Filter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_EBD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'Filter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_single_EBD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'Filter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=2');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_EBD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'Filter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'E.BD+ r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('13', 'T.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('14', 'E.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('17', 'E.BD+ r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('18', 'T.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('19', 'E.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_all_EBD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'Filter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'T.D r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'E.BD+ r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('13', 'T.D r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('16', 'REC A|NA|1|NC');
        Observer.Expect('17', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_EBD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.BD', 'Filter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_allf_EBD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.BD', 'Filter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_ED_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'Filter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_ED_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'Filter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'E.D+ r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'T.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('13', 'E.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('14', 'E.D+ r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('17', 'T.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('18', 'E.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('19', 'E.D+ r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_ED_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.D', 'Filter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('9', 'E.D+ r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_EAD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AD', 'Filter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_EAD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AD', 'Filter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'E.AD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('10', 'E.AD+ r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'T.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('13', 'E.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('14', 'E.AD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('15', 'E.AD+ r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('17', 'T.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('18', 'E.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('19', 'E.AD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('20', 'E.AD+ r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_EAD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.AD', 'Filter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('9', 'E.AD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('10', 'E.AD+ r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_TD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'FilterC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_single_TD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'FilterC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=2');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_TD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'FilterC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=FldA: FA x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=FldA: FA x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'T.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('13', 'T.D+ r=C|NA|1|NC f=FldA: FA x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('14', 'E.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC f=FldA: FA x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('17', 'T.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('18', 'T.D+ r=S|SA|1|SC f=FldA: FA x=S|SA|1|TW f=FldA: FA');
        Observer.Expect('19', 'E.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|TW f=FldA: FA');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC f=FldA: FA x=S|SA|1|TW f=FldA: FA');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_all_TD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'FilterC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('13', 'T.D+ r=C|NA|1|NC x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('16', 'REC A|NA|1|NC');
        Observer.Expect('17', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_TD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('T.D', 'FilterC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_allf_TD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('T.D', 'FilterC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_EBD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'FilterC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_single_EBD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'FilterC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=2');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_EBD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'FilterC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=FldA: FA x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=FldA: FA x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'E.BD+ r=C|NA|1|NC f=FldA: FA x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('13', 'T.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('14', 'E.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC f=FldA: FA x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('17', 'E.BD+ r=S|SA|1|SC f=FldA: FA x=S|SA|1|TW f=FldA: FA');
        Observer.Expect('18', 'T.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|TW f=FldA: FA');
        Observer.Expect('19', 'E.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|TW f=FldA: FA');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC f=FldA: FA x=S|SA|1|TW f=FldA: FA');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_all_EBD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'FilterC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('8', 'T.D r=B|NA|1|NC x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'E.BD+ r=C|NA|1|NC x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('13', 'T.D r=C|NA|1|NC x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('16', 'REC A|NA|1|NC');
        Observer.Expect('17', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_EBD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.BD', 'FilterC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_allf_EBD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.BD', 'FilterC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_ED_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'FilterC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_ED_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'FilterC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'E.D+ r=B|NA|1|NC f=FldA: FA x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=FldA: FA x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'T.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('13', 'E.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('14', 'E.D+ r=C|NA|1|NC f=FldA: FA x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC f=FldA: FA x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('17', 'T.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('18', 'E.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('19', 'E.D+ r=S|SA|1|SC f=FldA: FA x=S|SA|1|TW f=FldA: FA');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC f=FldA: FA x=S|SA|1|TW f=FldA: FA');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_ED_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.D', 'FilterC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('9', 'E.D+ r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_EAD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AD', 'FilterC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_EAD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AD', 'FilterC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'E.AD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('10', 'E.AD+ r=B|NA|1|NC f=FldA: FA x=B|NA|1|TW f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'T.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('13', 'E.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('14', 'E.AD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('15', 'E.AD+ r=C|NA|1|NC f=FldA: FA x=C|NA|1|TW f=FldA: FA');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('17', 'T.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('18', 'E.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('19', 'E.AD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('20', 'E.AD+ r=S|SA|1|SC f=FldA: FA x=S|SA|1|TW f=FldA: FA');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_EAD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.AD', 'FilterC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('9', 'E.AD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('10', 'E.AD+ r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|TW f=K: A..B, FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_TD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'ProcC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_single_TD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'ProcC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=2');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_TD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'ProcC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'T.D+ r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'T.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('18', 'T.D+ r=S|SA|1|SC x=S|SA|1|PMUT');
        Observer.Expect('19', 'E.D r=S|SA|1|SC x=S|SA|1|PMUT');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC x=S|SA|1|PMUT');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_all_TD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'ProcC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'T.D+ r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('16', 'REC A|NA|1|NC');
        Observer.Expect('17', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_TD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('T.D', 'ProcC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT f=K: A..B');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT f=K: A..B');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT f=K: A..B');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT f=K: A..B');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_allf_TD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('T.D', 'ProcC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_EBD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'ProcC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_single_EBD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'ProcC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=2');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_EBD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'ProcC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('8', 'T.D r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'E.BD+ r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('13', 'T.D r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'E.BD+ r=S|SA|1|SC x=S|SA|1|PMUT');
        Observer.Expect('18', 'T.D r=S|SA|1|SC x=S|SA|1|PMUT');
        Observer.Expect('19', 'E.D r=S|SA|1|SC x=S|SA|1|PMUT');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC x=S|SA|1|PMUT');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_all_EBD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'ProcC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('8', 'T.D r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'E.BD+ r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('13', 'T.D r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('16', 'REC A|NA|1|NC');
        Observer.Expect('17', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_EBD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.BD', 'ProcC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT f=K: A..B');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT f=K: A..B');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT f=K: A..B');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT f=K: A..B');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT f=K: A..B');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT f=K: A..B');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_allf_EBD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.BD', 'ProcC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_ED_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'ProcC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_ED_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'ProcC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'E.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('9', 'E.D+ r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'E.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('14', 'E.D+ r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'T.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('18', 'E.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('19', 'E.D+ r=S|SA|1|SC x=S|SA|1|PMUT');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC x=S|SA|1|PMUT');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_ED_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.D', 'ProcC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT f=K: A..B');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('9', 'E.D+ r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT f=K: A..B');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_EAD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AD', 'ProcC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_EAD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AD', 'ProcC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'E.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('9', 'E.AD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('10', 'E.AD+ r=B|NA|1|NC x=B|NA|1|PMUT');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'E.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('14', 'E.AD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('15', 'E.AD+ r=C|NA|1|NC x=C|NA|1|PMUT');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'T.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('18', 'E.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('19', 'E.AD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('20', 'E.AD+ r=S|SA|1|SC x=S|SA|1|PMUT');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_EAD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.AD', 'ProcC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC f=K: A..B x=A|NA|1|PMUT f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('9', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('10', 'E.AD+ r=B|NA|1|NC f=K: A..B x=B|NA|1|PMUT f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_TD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'ProcFilter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_single_TD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'ProcFilter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=2');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_TD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'ProcFilter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=FldA: FA x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=FldA: FA x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'T.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('13', 'T.D+ r=C|NA|1|NC f=FldA: FA x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('14', 'E.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC f=FldA: FA x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('17', 'T.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('18', 'T.D+ r=S|SA|1|SC f=FldA: FA x=S|SA|1|PC f=FldA: FA');
        Observer.Expect('19', 'E.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|PC f=FldA: FA');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC f=FldA: FA x=S|SA|1|PC f=FldA: FA');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_all_TD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'ProcFilter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('13', 'T.D+ r=C|NA|1|NC x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('16', 'REC A|NA|1|NC');
        Observer.Expect('17', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_TD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('T.D', 'ProcFilter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_allf_TD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('T.D', 'ProcFilter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=K: A..B x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=K: A..B x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_EBD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'ProcFilter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_single_EBD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'ProcFilter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=2');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_EBD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'ProcFilter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=FldA: FA x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=FldA: FA x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'E.BD+ r=C|NA|1|NC f=FldA: FA x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('13', 'T.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('14', 'E.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC f=FldA: FA x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('17', 'E.BD+ r=S|SA|1|SC f=FldA: FA x=S|SA|1|PC f=FldA: FA');
        Observer.Expect('18', 'T.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|PC f=FldA: FA');
        Observer.Expect('19', 'E.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|PC f=FldA: FA');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC f=FldA: FA x=S|SA|1|PC f=FldA: FA');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_all_EBD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'ProcFilter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('8', 'T.D r=B|NA|1|NC x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'E.BD+ r=C|NA|1|NC x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('13', 'T.D r=C|NA|1|NC x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('16', 'REC A|NA|1|NC');
        Observer.Expect('17', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_EBD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.BD', 'ProcFilter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_allf_EBD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.BD', 'ProcFilter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A..B x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=K: A..B x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_ED_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'ProcFilter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_ED_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'ProcFilter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'E.D+ r=B|NA|1|NC f=FldA: FA x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=FldA: FA x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'T.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('13', 'E.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('14', 'E.D+ r=C|NA|1|NC f=FldA: FA x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC f=FldA: FA x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('17', 'T.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('18', 'E.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('19', 'E.D+ r=S|SA|1|SC f=FldA: FA x=S|SA|1|PC f=FldA: FA');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC f=FldA: FA x=S|SA|1|PC f=FldA: FA');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_ED_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.D', 'ProcFilter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('9', 'E.D+ r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_EAD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AD', 'ProcFilter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_EAD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AD', 'ProcFilter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'E.AD r=B|NA|1|NC f=FldA: FA x=B|NA|1|NC f=FldA: FA');
        Observer.Expect('10', 'E.AD+ r=B|NA|1|NC f=FldA: FA x=B|NA|1|PC f=FldA: FA');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('12', 'T.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('13', 'E.D r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('14', 'E.AD r=C|NA|1|NC f=FldA: FA x=C|NA|1|NC f=FldA: FA');
        Observer.Expect('15', 'E.AD+ r=C|NA|1|NC f=FldA: FA x=C|NA|1|PC f=FldA: FA');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('17', 'T.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('18', 'E.D r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('19', 'E.AD r=S|SA|1|SC f=FldA: FA x=S|SA|1|SC f=FldA: FA');
        Observer.Expect('20', 'E.AD+ r=S|SA|1|SC f=FldA: FA x=S|SA|1|PC f=FldA: FA');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_EAD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.AD', 'ProcFilter');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC f=K: A..B, FldA: FA x=A|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('9', 'E.AD r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|NC f=K: A..B, FldA: FA');
        Observer.Expect('10', 'E.AD+ r=B|NA|1|NC f=K: A..B, FldA: FA x=B|NA|1|PC f=K: A..B, FldA: FA');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_TD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'VarC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_single_TD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'VarC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=2');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_TD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'VarC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'T.D+ r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'T.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('18', 'T.D+ r=S|SA|1|SC x=S|SA|1|HW');
        Observer.Expect('19', 'E.D r=S|SA|1|SC x=S|SA|1|HW');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC x=S|SA|1|HW');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_all_TD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.D', 'VarC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'T.D+ r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('16', 'REC A|NA|1|NC');
        Observer.Expect('17', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_TD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('T.D', 'VarC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=K: A..B x=A|NA|1|HW f=K: A..B');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|HW f=K: A..B');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|HW f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=K: A..B x=B|NA|1|HW f=K: A..B');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|HW f=K: A..B');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|HW f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_allf_TD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('T.D', 'VarC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('3', 'T.D+ r=A|NA|1|NC f=K: A..B x=A|NA|1|HW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|HW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|HW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC');
        Observer.Expect('8', 'T.D+ r=B|NA|1|NC f=K: A..B x=B|NA|1|HW');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|HW');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|HW');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_EBD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'VarC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_single_EBD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'VarC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=2');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_EBD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'VarC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('8', 'T.D r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'E.BD+ r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('13', 'T.D r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'E.BD+ r=S|SA|1|SC x=S|SA|1|HW');
        Observer.Expect('18', 'T.D r=S|SA|1|SC x=S|SA|1|HW');
        Observer.Expect('19', 'E.D r=S|SA|1|SC x=S|SA|1|HW');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC x=S|SA|1|HW');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_all_EBD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'VarC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('8', 'T.D r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('9', 'E.D r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'E.BD+ r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('13', 'T.D r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('14', 'E.D r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('16', 'REC A|NA|1|NC');
        Observer.Expect('17', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_EBD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.BD', 'VarC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A..B x=A|NA|1|HW f=K: A..B');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|HW f=K: A..B');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|HW f=K: A..B');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|HW f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=K: A..B x=B|NA|1|HW f=K: A..B');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|HW f=K: A..B');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|HW f=K: A..B');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|HW f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_DelTmp_allf_EBD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.BD', 'VarC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A..B x=A|NA|1|HW');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|HW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|HW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|HW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC');
        Observer.Expect('7', 'E.BD+ r=B|NA|1|NC f=K: A..B x=B|NA|1|HW');
        Observer.Expect('8', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|HW');
        Observer.Expect('9', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|HW');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|HW');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_ED_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'VarC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_ED_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'VarC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'E.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('9', 'E.D+ r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'E.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('14', 'E.D+ r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('15', 'E.AD r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'T.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('18', 'E.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('19', 'E.D+ r=S|SA|1|SC x=S|SA|1|HW');
        Observer.Expect('20', 'E.AD r=S|SA|1|SC x=S|SA|1|HW');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_ED_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.D', 'VarC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=K: A..B x=A|NA|1|HW f=K: A..B');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|HW f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('9', 'E.D+ r=B|NA|1|NC f=K: A..B x=B|NA|1|HW f=K: A..B');
        Observer.Expect('10', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|HW f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_single_EAD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AD', 'VarC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_all_EAD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AD', 'VarC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('7', 'T.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('8', 'E.D r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('9', 'E.AD r=B|NA|1|NC x=B|NA|1|NC');
        Observer.Expect('10', 'E.AD+ r=B|NA|1|NC x=B|NA|1|HW');
        Observer.Expect('11', 'E.BD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('12', 'T.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('13', 'E.D r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('14', 'E.AD r=C|NA|1|NC x=C|NA|1|NC');
        Observer.Expect('15', 'E.AD+ r=C|NA|1|NC x=C|NA|1|HW');
        Observer.Expect('16', 'E.BD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('17', 'T.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('18', 'E.D r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('19', 'E.AD r=S|SA|1|SC x=S|SA|1|SC');
        Observer.Expect('20', 'E.AD+ r=S|SA|1|SC x=S|SA|1|HW');
        Observer.Expect('21', 'REC A|NA|1|NC');
        Observer.Expect('22', 'DB count=0');
        Observer.Verify();
    end;

    [Test]
    procedure G2_Del_allf_EAD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        R.SetRange(K, 'A', 'B');
        Log.Reset();
        Log.SetAct('E.AD', 'VarC');
        R.DeleteAll(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('2', 'T.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('3', 'E.D r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('4', 'E.AD r=A|NA|1|NC f=K: A..B x=A|NA|1|NC f=K: A..B');
        Observer.Expect('5', 'E.AD+ r=A|NA|1|NC f=K: A..B x=A|NA|1|HW f=K: A..B');
        Observer.Expect('6', 'E.BD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('7', 'T.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('8', 'E.D r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('9', 'E.AD r=B|NA|1|NC f=K: A..B x=B|NA|1|NC f=K: A..B');
        Observer.Expect('10', 'E.AD+ r=B|NA|1|NC f=K: A..B x=B|NA|1|HW f=K: A..B');
        Observer.Expect('11', 'REC A|NA|1|NC f=K: A..B');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_gFG()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gFG');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g FilterGroup=0');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_gFG()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'gFG');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g FilterGroup=0');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_gFG()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gFG');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g FilterGroup=0');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_gFG()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'gFG');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g FilterGroup=0');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_gFG()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'gFG');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g FilterGroup=0');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_gFG()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'gFG');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'g FilterGroup=0');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_gFG()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'gFG');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g FilterGroup=0');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'DB count=3');
        Observer.Expect('9', 'DB B|NA|1|NC');
        Observer.Expect('10', 'DB C|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_gMO()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gMO');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g MarkedOnly=No');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_gMO()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'gMO');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g MarkedOnly=No');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_gMO()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gMO');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g MarkedOnly=No');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_gMO()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'gMO');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g MarkedOnly=No');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_gMO()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'gMO');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g MarkedOnly=No');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_gMO()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'gMO');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'g MarkedOnly=No');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_gMO()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'gMO');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g MarkedOnly=No');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'DB count=3');
        Observer.Expect('9', 'DB B|NA|1|NC');
        Observer.Expect('10', 'DB C|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_gAsc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gAsc');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g Ascending=Yes');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_gAsc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'gAsc');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g Ascending=Yes');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_gAsc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gAsc');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g Ascending=Yes');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_gAsc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'gAsc');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g Ascending=Yes');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_gAsc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'gAsc');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g Ascending=Yes');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_gAsc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'gAsc');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'g Ascending=Yes');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_gAsc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'gAsc');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g Ascending=Yes');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'DB count=3');
        Observer.Expect('9', 'DB B|NA|1|NC');
        Observer.Expect('10', 'DB C|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_gSV()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gSV');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g GetView=VERSION(1) SORTING(K)');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_gSV()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'gSV');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g GetView=VERSION(1) SORTING(K)');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_gSV()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gSV');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g GetView=VERSION(1) SORTING(K)');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_gSV()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'gSV');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g GetView=VERSION(1) SORTING(K)');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_gSV()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'gSV');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g GetView=VERSION(1) SORTING(K)');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_gSV()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'gSV');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'g GetView=VERSION(1) SORTING(K)');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_gSV()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'gSV');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g GetView=VERSION(1) SORTING(K)');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'DB count=3');
        Observer.Expect('9', 'DB B|NA|1|NC');
        Observer.Expect('10', 'DB C|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_gF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gF');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g GetFilter=');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_gF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'gF');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g GetFilter=');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_gF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gF');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g GetFilter=');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_gF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'gF');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g GetFilter=');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_gF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'gF');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g GetFilter=');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_gF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'gF');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'g GetFilter=');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_gF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'gF');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g GetFilter=');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'DB count=3');
        Observer.Expect('9', 'DB B|NA|1|NC');
        Observer.Expect('10', 'DB C|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_gHF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gHF');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g HasFilter=No');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_gHF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'gHF');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g HasFilter=No');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_gHF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gHF');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g HasFilter=No');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_gHF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'gHF');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g HasFilter=No');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_gHF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'gHF');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g HasFilter=No');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_gHF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'gHF');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'g HasFilter=No');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_gHF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'gHF');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g HasFilter=No');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'DB count=3');
        Observer.Expect('9', 'DB B|NA|1|NC');
        Observer.Expect('10', 'DB C|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_gMk()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gMk');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g Mark=No');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_gMk()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'gMk');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g Mark=No');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_gMk()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gMk');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g Mark=No');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_gMk()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'gMk');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g Mark=No');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_gMk()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'gMk');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g Mark=No');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_gMk()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'gMk');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'g Mark=No');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_gMk()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'gMk');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g Mark=No');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'DB count=3');
        Observer.Expect('9', 'DB B|NA|1|NC');
        Observer.Expect('10', 'DB C|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_gCK()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gCK');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g CurrentKey=K');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_gCK()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'gCK');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g CurrentKey=K');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_gCK()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'gCK');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g CurrentKey=K');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_gCK()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'gCK');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g CurrentKey=K');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_gCK()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'gCK');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'g CurrentKey=K');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_gCK()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'gCK');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'g CurrentKey=K');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_gCK()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'gCK');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'g CurrentKey=K');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'DB count=3');
        Observer.Expect('9', 'DB B|NA|1|NC');
        Observer.Expect('10', 'DB C|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sFG()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sFG');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('3', 'T.I r=A|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('4', 'E.I r=A|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('6', 'REC A|NA|1|NC fg=2');
        Observer.Expect('7', 'P.X r=A|NA|1|NC fg=2 x=||0| fg=2');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sFG()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sFG');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('6', 'REC A|NA|1|NC fg=2');
        Observer.Expect('7', 'P.X r=A|NA|1|NC fg=2 x=||0| fg=2');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sFG()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sFG');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC fg=2');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC fg=2');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC fg=2');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC fg=2');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| fg=2');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sFG()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sFG');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sFG()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sFG');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sFG()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sFG');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('7', 'REC A9|NA|1|NC fg=2');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sFG()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sFG');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('3', 'T.D r=A|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('4', 'E.D r=A|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC fg=2 x=A|NA|1|NC fg=2');
        Observer.Expect('6', 'REC A|NA|1|NC fg=2');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sFG0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sFG0');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sFG0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sFG0');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sFG0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sFG0');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sFG0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sFG0');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sFG0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sFG0');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sFG0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sFG0');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sFG0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sFG0');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sMO()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sMO');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('4', 'E.I r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('6', 'REC A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=Marked: Yes mo x=||0| f=Marked: Yes mo');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sMO()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sMO');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('6', 'REC A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=Marked: Yes mo x=||0| f=Marked: Yes mo');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sMO()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sMO');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| f=Marked: Yes mo');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sMO()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sMO');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sMO()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sMO');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sMO()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sMO');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('7', 'REC A9|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sMO()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sMO');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('6', 'REC A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sAsc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sAsc');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('3', 'T.I r=A|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('4', 'E.I r=A|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('6', 'REC A|NA|1|NC desc');
        Observer.Expect('7', 'P.X r=A|NA|1|NC desc x=||0| desc');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sAsc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sAsc');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('6', 'REC A|NA|1|NC desc');
        Observer.Expect('7', 'P.X r=A|NA|1|NC desc x=||0| desc');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sAsc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sAsc');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC desc');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC desc');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC desc');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC desc');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| desc');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sAsc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sAsc');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sAsc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sAsc');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sAsc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sAsc');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('7', 'REC A9|NA|1|NC desc');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sAsc()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sAsc');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('3', 'T.D r=A|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('4', 'E.D r=A|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC desc x=A|NA|1|NC desc');
        Observer.Expect('6', 'REC A|NA|1|NC desc');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sSV()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sSV');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA ck=FldA x=||0| f=FldA: FA ck=FldA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sSV()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sSV');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA ck=FldA x=||0| f=FldA: FA ck=FldA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sSV()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sSV');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| f=FldA: FA ck=FldA');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sSV()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sSV');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sSV()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sSV');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sSV()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sSV');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sSV()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sSV');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA ck=FldA x=A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA ck=FldA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sMk()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sMk');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sMk()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sMk');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sMk()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sMk');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sMk()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sMk');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sMk()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sMk');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sMk()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sMk');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sMk()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sMk');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sMkR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sMkR');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'm Mark=Yes RecMark=Yes');
        Observer.Expect('3', 'm n=0 rn=0');
        Observer.Expect('4', 'E.BI+ r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('5', 'T.I r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('6', 'E.I r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('8', 'REC A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('9', 'P.X r=A|NA|1|NC f=Marked: Yes mo x=||0| f=Marked: Yes mo');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Expect('12', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sMkR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sMkR');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'm Mark=Yes RecMark=Yes');
        Observer.Expect('5', 'm n=0 rn=0');
        Observer.Expect('6', 'E.I+ r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('8', 'REC A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('9', 'P.X r=A|NA|1|NC f=Marked: Yes mo x=||0| f=Marked: Yes mo');
        Observer.Expect('10', 'DB count=2');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Expect('12', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sMkR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sMkR');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'm Mark=Yes RecMark=No');
        Observer.Expect('3', 'm n=0 rn=0');
        Observer.Expect('4', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('5', 'T.I r=A|NA|1|NC x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('6', 'E.I r=A|NA|1|NC x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('7', 'E.AI r=A|NA|1|NC x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('8', 'REC A|NA|1|NC');
        Observer.Expect('9', 'P.X r=A|NA|1|NC x=||0| f=Marked: Yes mo');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sMkR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sMkR');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'm Mark=Yes RecMark=No');
        Observer.Expect('3', 'm n=1 rn=1');
        Observer.Expect('4', 'E.BR+ r=A9|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('5', 'T.R r=A9|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('6', 'E.R r=A9|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('7', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'REC A9|NA|1|NC');
        Observer.Expect('10', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sMkR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sMkR');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'm Mark=Yes RecMark=No');
        Observer.Expect('5', 'm n=1 rn=1');
        Observer.Expect('6', 'E.R+ r=A9|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('7', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'REC A9|NA|1|NC');
        Observer.Expect('10', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sMkR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sMkR');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'm Mark=Yes RecMark=No');
        Observer.Expect('6', 'm n=0 rn=0');
        Observer.Expect('7', 'E.AR+ r=A9|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('8', 'S.AR r=A9|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('9', 'REC A9|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('10', 'P.X r=A9|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sMkR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sMkR');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'm Mark=Yes RecMark=Yes');
        Observer.Expect('3', 'm n=1 rn=1');
        Observer.Expect('4', 'E.BD+ r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('5', 'T.D r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('6', 'E.D r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('7', 'E.AD r=A|NA|1|NC f=Marked: Yes mo x=A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('8', 'REC A|NA|1|NC f=Marked: Yes mo');
        Observer.Expect('9', 'DB count=3');
        Observer.Expect('10', 'DB B|NA|1|NC');
        Observer.Expect('11', 'DB C|NA|1|NC');
        Observer.Expect('12', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sClMR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sClMR');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'm Mark=No RecMark=No');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sClMR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sClMR');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'm Mark=No RecMark=No');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sClMR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sClMR');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'm Mark=No RecMark=No');
        Observer.Expect('3', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sClMR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sClMR');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'm Mark=No RecMark=No');
        Observer.Expect('3', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sClMR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sClMR');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'm Mark=No RecMark=No');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sClMR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sClMR');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'm Mark=No RecMark=No');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sClMR()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sClMR');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'm Mark=No RecMark=No');
        Observer.Expect('3', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'DB count=3');
        Observer.Expect('9', 'DB B|NA|1|NC');
        Observer.Expect('10', 'DB C|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sClM()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sClM');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sClM()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sClM');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sClM()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sClM');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sClM()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sClM');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sClM()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sClM');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sClM()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sClM');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sClM()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sClM');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sSRF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sSRF');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('4', 'E.I r=A|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('6', 'REC A|NA|1|NC f=K: A');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=K: A x=||0| f=K: A');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sSRF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sSRF');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('6', 'REC A|NA|1|NC f=K: A');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=K: A x=||0| f=K: A');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sSRF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sSRF');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC f=K: A');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC f=K: A');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC f=K: A');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC f=K: A');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| f=K: A');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sSRF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sSRF');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sSRF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sSRF');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sSRF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sSRF');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('7', 'REC A9|NA|1|NC f=K: A');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sSRF()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sSRF');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=K: A x=A|NA|1|NC f=K: A');
        Observer.Expect('6', 'REC A|NA|1|NC f=K: A');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sCFi()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sCFi');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sCFi()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sCFi');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sCFi()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sCFi');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sCFi()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sCFi');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sCFi()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sCFi');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sCFi()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sCFi');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sCFi()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sCFi');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sCFo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sCFo');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: OA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: OA x=||0| f=FldA: OA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sCFo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sCFo');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: OA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: OA x=||0| f=FldA: OA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sCFo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sCFo');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| f=FldA: OA');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sCFo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sCFo');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sCFo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sCFo');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sCFo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sCFo');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: OA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sCFo()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sCFo');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: OA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sCFs()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sCFs');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: OA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: OA x=||0| f=FldA: OA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sCFs()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sCFs');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: OA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: OA x=||0| f=FldA: OA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sCFs()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sCFs');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| f=FldA: OA');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sCFs()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sCFs');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sCFs()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sCFs');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sCFs()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sCFs');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: OA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sCFs()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sCFs');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: OA x=A|NA|1|NC f=FldA: OA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: OA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sCFx()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sCFx');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sCFx()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sCFx');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sCFx()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sCFx');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sCFx()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sCFx');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sCFx()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sCFx');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sCFx()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sCFx');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sCFx()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sCFx');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EBI_sChC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sChC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ins_EI_sChC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'sChC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_InsTmp_EBI_sChC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'sChC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EBR_sChC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'sChC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_ER_sChC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'sChC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Ren_EAR_sChC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'sChC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G3_Del_EBD_sChC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'sChC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_GetHitW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetHitW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_TI_GetHitW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetHitW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_GetHitW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetHitW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_TI_GetHitW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetHitW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Del_GetHitW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'GetHitW');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ren_GetHitW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'GetHitW');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_GetMissW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetMissW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_TI_GetMissW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetMissW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_GetMissW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetMissW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_TI_GetMissW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetMissW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Del_GetMissW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'GetMissW');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ren_GetMissW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'GetMissW');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_GetHit_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetHit');
        Log.SetAct('E.I', 'C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_TI_GetHit_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetHit');
        Log.SetAct('T.I', 'C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_GetHit_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetHit');
        Log.SetAct('E.I', 'C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_TI_GetHit_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetHit');
        Log.SetAct('T.I', 'C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Del_GetHit_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'GetHit');
        Log.SetAct('E.D', 'C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('5', 'E.D+ r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=S|SA|1|TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'DB count=3');
        Observer.Expect('9', 'DB B|NA|1|NC');
        Observer.Expect('10', 'DB C|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ren_GetHit_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'GetHit');
        Log.SetAct('E.R', 'C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_GetMiss_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetMiss');
        Log.SetAct('E.I', 'C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_TI_GetMiss_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetMiss');
        Log.SetAct('T.I', 'C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=2');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_GetMiss_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetMiss');
        Log.SetAct('E.I', 'C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_TI_GetMiss_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetMiss');
        Log.SetAct('T.I', 'C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('5', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Del_GetMiss_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'GetMiss');
        Log.SetAct('E.D', 'C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'REC A|NA|1|NC');
        Observer.Expect('8', 'DB count=3');
        Observer.Expect('9', 'DB B|NA|1|NC');
        Observer.Expect('10', 'DB C|NA|1|NC');
        Observer.Expect('11', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ren_GetMiss_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'GetMiss');
        Log.SetAct('E.R', 'C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_Inner_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'Inner');
        Log.SetAct('E.I', 'C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'IN xRec.Get(X)=No');
        Observer.Expect('3', 'IN xRec.Get(I)=No');
        Observer.Expect('4', 'IN xRec.FldC=');
        Observer.Expect('5', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB A|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_TI_Inner_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'Inner');
        Log.SetAct('T.I', 'C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'IN xRec.Get(X)=No');
        Observer.Expect('3', 'IN xRec.Get(I)=No');
        Observer.Expect('4', 'IN xRec.FldC=');
        Observer.Expect('5', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'DB count=2');
        Observer.Expect('13', 'DB A|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_Inner_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'Inner');
        Log.SetAct('E.I', 'C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'IN xRec.Get(X)=No');
        Observer.Expect('3', 'IN xRec.Get(I)=No');
        Observer.Expect('4', 'IN xRec.FldC=');
        Observer.Expect('5', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_TI_Inner_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'Inner');
        Log.SetAct('T.I', 'C');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'IN xRec.Get(X)=No');
        Observer.Expect('3', 'IN xRec.Get(I)=No');
        Observer.Expect('4', 'IN xRec.FldC=');
        Observer.Expect('5', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Del_Inner_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'Inner');
        Log.SetAct('E.D', 'C');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'IN xRec.Get(X)=No');
        Observer.Expect('3', 'IN xRec.Get(I)=No');
        Observer.Expect('4', 'IN xRec.FldC=');
        Observer.Expect('5', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.D+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'REC A|NA|1|NC');
        Observer.Expect('11', 'DB count=3');
        Observer.Expect('12', 'DB B|NA|1|NC');
        Observer.Expect('13', 'DB C|NA|1|NC');
        Observer.Expect('14', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ren_Inner_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'Inner');
        Log.SetAct('E.R', 'C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'IN xRec.Get(X)=No');
        Observer.Expect('3', 'IN xRec.Get(I)=No');
        Observer.Expect('4', 'IN xRec.FldC=');
        Observer.Expect('5', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('8', 'E.R+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('11', 'REC A9|NA|1|NC');
        Observer.Expect('12', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('13', 'DB count=1');
        Observer.Expect('14', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_InnerW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'InnerW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'IN xRec.Get(X)=No');
        Observer.Expect('3', 'IN xRec.Get(I)=No');
        Observer.Expect('4', 'IN xRec.FldC=');
        Observer.Expect('5', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'DB count=2');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_TI_InnerW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'InnerW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'IN xRec.Get(X)=No');
        Observer.Expect('3', 'IN xRec.Get(I)=No');
        Observer.Expect('4', 'IN xRec.FldC=');
        Observer.Expect('5', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'DB count=2');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_InnerW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'InnerW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'IN xRec.Get(X)=No');
        Observer.Expect('3', 'IN xRec.Get(I)=No');
        Observer.Expect('4', 'IN xRec.FldC=');
        Observer.Expect('5', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_TI_InnerW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'InnerW');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'IN xRec.Get(X)=No');
        Observer.Expect('3', 'IN xRec.Get(I)=No');
        Observer.Expect('4', 'IN xRec.FldC=');
        Observer.Expect('5', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'T.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.I r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AI r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('11', 'DB count=1');
        Observer.Expect('12', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Del_InnerW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'InnerW');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'IN xRec.Get(X)=No');
        Observer.Expect('3', 'IN xRec.Get(I)=No');
        Observer.Expect('4', 'IN xRec.FldC=');
        Observer.Expect('5', 'E.BD+ r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'T.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.D r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AD r=A|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'REC A|NA|1|NC');
        Observer.Expect('10', 'DB count=3');
        Observer.Expect('11', 'DB B|NA|1|NC');
        Observer.Expect('12', 'DB C|NA|1|NC');
        Observer.Expect('13', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ren_InnerW_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'InnerW');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'IN xRec.Get(X)=No');
        Observer.Expect('3', 'IN xRec.Get(I)=No');
        Observer.Expect('4', 'IN xRec.FldC=');
        Observer.Expect('5', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'T.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'E.R r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('8', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('10', 'REC A9|NA|1|NC');
        Observer.Expect('11', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('12', 'DB count=1');
        Observer.Expect('13', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_GetHit_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetHit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_TI_GetHit_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetHit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_GetHit_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetHit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_TI_GetHit_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetHit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Del_GetHit_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'GetHit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=S|SA|1|SC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ren_GetHit_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'GetHit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_GetMiss_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetMiss');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ins_TI_GetMiss_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetMiss');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_GetMiss_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetMiss');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_InsTmp_TI_GetMiss_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'GetMiss');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Del_GetMiss_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'GetMiss');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G4_Ren_GetMiss_none()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'GetMiss');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_EAR_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_EAR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_EAR_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'FilterC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_EAR_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'ProcC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_EAR_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'ProcFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_EAR_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'ProcInit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_EAR_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'VarC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_EAR_VarFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'VarFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_SAR_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('S.AR', 'C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_SAR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('S.AR', 'Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_SAR_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('S.AR', 'FilterC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_SAR_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('S.AR', 'ProcC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_SAR_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('S.AR', 'ProcFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_SAR_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('S.AR', 'ProcInit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_SAR_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('S.AR', 'VarC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_SAR_VarFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('S.AR', 'VarFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_EAR_SAR_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'ProcC');
        Log.SetAct('S.AR', 'ProcC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AR+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_ER_EAR_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'ProcC');
        Log.SetAct('E.AR', 'ProcC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('8', 'REC A9|NA|1|NC');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_EAR_SAR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AR', 'Filter');
        Log.SetAct('S.AR', 'Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'S.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_blank_ER_EAR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'Filter');
        Log.SetAct('E.AR', 'Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_EAR_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('E.AR', 'C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_EAR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('E.AR', 'Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_EAR_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('E.AR', 'FilterC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_EAR_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('E.AR', 'ProcC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PMUT f=FldA: <>ZZ');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PMUT f=FldA: <>ZZ');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PMUT f=FldA: <>ZZ');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_EAR_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('E.AR', 'ProcFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_EAR_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('E.AR', 'ProcInit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: <>ZZ x=A||0| f=FldA: <>ZZ');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A||0| f=FldA: <>ZZ');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A||0| f=FldA: <>ZZ');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_EAR_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('E.AR', 'VarC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|HW f=FldA: <>ZZ');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|HW f=FldA: <>ZZ');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|HW f=FldA: <>ZZ');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_EAR_VarFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('E.AR', 'VarFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_SAR_C()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('S.AR', 'C');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|TW f=FldA: <>ZZ');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_SAR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('S.AR', 'Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_SAR_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('S.AR', 'FilterC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_SAR_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('S.AR', 'ProcC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PMUT f=FldA: <>ZZ');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PMUT f=FldA: <>ZZ');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_SAR_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('S.AR', 'ProcFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_SAR_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('S.AR', 'ProcInit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC f=FldA: <>ZZ x=A||0| f=FldA: <>ZZ');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A||0| f=FldA: <>ZZ');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_SAR_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('S.AR', 'VarC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|HW f=FldA: <>ZZ');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|HW f=FldA: <>ZZ');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_SAR_VarFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('S.AR', 'VarFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'S.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('6', 'S.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('7', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_EAR_SAR_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('E.AR', 'ProcC');
        Log.SetAct('S.AR', 'ProcC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PMUT f=FldA: <>ZZ');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PMUT f=FldA: <>ZZ');
        Observer.Expect('7', 'S.AR+ r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PMUT f=FldA: <>ZZ');
        Observer.Expect('8', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PMUT f=FldA: <>ZZ');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_ER_EAR_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('E.R', 'ProcC');
        Log.SetAct('E.AR', 'ProcC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PMUT f=FldA: <>ZZ');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PMUT f=FldA: <>ZZ');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PMUT f=FldA: <>ZZ');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PMUT f=FldA: <>ZZ');
        Observer.Expect('8', 'REC A9|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|PMUT f=FldA: <>ZZ');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_EAR_SAR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('E.AR', 'Filter');
        Log.SetAct('S.AR', 'Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('5', 'E.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'S.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G5_Ren_f_ER_EAR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        R.SetFilter(FldA, '<>ZZ');
        Log.Reset();
        Log.SetAct('E.R', 'Filter');
        Log.SetAct('E.AR', 'Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC f=FldA: <>ZZ x=A|NA|1|NC f=FldA: <>ZZ');
        Observer.Expect('6', 'E.AR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'S.AR r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('8', 'REC A9|NA|1|NC f=FldA: FA');
        Observer.Expect('9', 'P.X r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('10', 'DB count=1');
        Observer.Expect('11', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_TI_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'Init');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_TI_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'Init');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EBI_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'Init');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_EBI_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'Init');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EI_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'Init');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EAI_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'Init');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_EBD_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'Init');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_ED_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'Init');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_EBR_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'Init');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_ER_Init()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'Init');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_TI_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'Filter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_TI_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'Filter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EBI_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'Filter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_EBI_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'Filter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EI_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'Filter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EAI_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'Filter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_EBD_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'Filter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_ED_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'Filter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_EBR_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_ER_Filter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'Filter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|NC f=FldA: FA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_TI_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'FilterC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_TI_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'FilterC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EBI_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'FilterC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_EBI_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'FilterC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EI_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'FilterC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EAI_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'FilterC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_EBD_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'FilterC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_ED_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'FilterC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_EBR_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'FilterC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_ER_FilterC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'FilterC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|TW f=FldA: FA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|TW');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_TI_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'ProcInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_TI_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'ProcInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EBI_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'ProcInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_EBI_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'ProcInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EI_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'ProcInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EAI_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'ProcInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_EBD_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'ProcInit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_ED_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'ProcInit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_EBR_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'ProcInit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_ER_ProcInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'ProcInit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_TI_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'ProcFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_TI_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'ProcFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EBI_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'ProcFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_EBI_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'ProcFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EI_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'ProcFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EAI_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'ProcFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_EBD_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'ProcFilter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_ED_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'ProcFilter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_EBR_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'ProcFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|PC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|PC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|PC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_ER_ProcFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'ProcFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|PC f=FldA: FA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|PC');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|PC');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|PC');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_TI_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'VarInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_TI_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'VarInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EBI_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'VarInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_EBI_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'VarInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EI_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'VarInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EAI_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'VarInit');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_EBD_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'VarInit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_ED_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'VarInit');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_EBR_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'VarInit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_ER_VarInit()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'VarInit');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A||0|');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A||0|');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A||0|');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_TI_VarFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'VarFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_TI_VarFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'VarFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EBI_VarFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'VarFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_EBI_VarFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'VarFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EI_VarFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'VarFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EAI_VarFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'VarFilter');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'P.X r=A|NA|1|NC f=FldA: FA x=||0| f=FldA: FA');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_EBD_VarFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'VarFilter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('3', 'T.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('4', 'E.D r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_ED_VarFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'VarFilter');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('6', 'REC A|NA|1|NC f=FldA: FA');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_EBR_VarFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'VarFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_ER_VarFilter()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'VarFilter');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC f=FldA: FA x=A|NA|1|HW f=FldA: FA');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_TI_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'ProcC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_TI_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'ProcC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EBI_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'ProcC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_EBI_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'ProcC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EI_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'ProcC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EAI_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'ProcC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_EBD_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'ProcC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_ED_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'ProcC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_EBR_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'ProcC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_ER_ProcC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'ProcC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|PMUT');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_TI_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'VarC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_TI_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('T.I', 'VarC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EBI_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'VarC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_InsTmp_EBI_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BI', 'VarC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EI_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.I', 'VarC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ins_EAI_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.AI', 'VarC');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.AI r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('5', 'E.AI+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0|');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_EBD_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'VarC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Del_ED_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.D', 'VarC');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.D r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.D+ r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_EBR_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BR', 'VarC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BR+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('3', 'T.R r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('4', 'E.R r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G6_Ren_ER_VarC()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.R', 'VarC');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=A|NA|1|HW');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_TI_CopyRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyRec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'T.I+ r=A|NA|99|NC x=A|NA|99|NC xn=1 xtmp=No');
        Observer.Expect('4', 'E.I r=A|NA|99|NC x=A|NA|99|NC xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|99|NC x=A|NA|99|NC xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|99|NC');
        Observer.Expect('7', 'P.X r=A|NA|99|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|99|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_TI_CopyRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyRec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'T.I+ r=A|NA|99|NC x=A|NA|99|NC xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|99|NC x=A|NA|99|NC xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|99|NC x=A|NA|99|NC xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|99|NC');
        Observer.Expect('7', 'P.X r=A|NA|99|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EBI_CopyRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyRec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'E.BI+ r=A|NA|99|NC x=A|NA|99|NC xn=1 xtmp=No');
        Observer.Expect('3', 'T.I r=A|NA|99|NC x=A|NA|99|NC xn=1 xtmp=No');
        Observer.Expect('4', 'E.I r=A|NA|99|NC x=A|NA|99|NC xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|99|NC x=A|NA|99|NC xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|99|NC');
        Observer.Expect('7', 'P.X r=A|NA|99|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|99|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EBI_CopyRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyRec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'E.BI+ r=A|NA|99|NC x=A|NA|99|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'T.I r=A|NA|99|NC x=A|NA|99|NC xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|99|NC x=A|NA|99|NC xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|99|NC x=A|NA|99|NC xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|99|NC');
        Observer.Expect('7', 'P.X r=A|NA|99|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EI_CopyRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyRec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('4', 'E.I+ r=A|NA|99|NC x=A|NA|99|NC xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|99|NC x=A|NA|99|NC xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|99|NC');
        Observer.Expect('7', 'P.X r=A|NA|99|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|99|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EI_CopyRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyRec');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I+ r=A|NA|99|NC x=A|NA|99|NC xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|99|NC x=A|NA|99|NC xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|99|NC');
        Observer.Expect('7', 'P.X r=A|NA|99|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Del_EBD_CopyRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'CopyRec');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('3', 'T.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('4', 'E.D r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('5', 'E.AD r=A|NA|99|NC x=A|NA|99|NC');
        Observer.Expect('6', 'REC A|NA|99|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ren_ER_CopyRec()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.R', 'CopyRec');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('4', 'E.R+ r=A9|NA|99|NC x=A9|NA|99|NC xn=1 xtmp=No');
        Observer.Expect('5', 'E.AR r=A9|NA|99|NC x=A9|NA|99|NC xn=1 xtmp=No');
        Observer.Expect('6', 'S.AR r=A9|NA|99|NC x=A9|NA|99|NC xn=1 xtmp=No');
        Observer.Expect('7', 'REC A9|NA|99|NC');
        Observer.Expect('8', 'P.X r=A9|NA|99|NC x=A9|NA|99|NC xn=1 xtmp=No');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|99|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_TI_CopyO0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyO0');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_TI_CopyO0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyO0');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EBI_CopyO0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyO0');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EBI_CopyO0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyO0');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EI_CopyO0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyO0');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EI_CopyO0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyO0');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Del_EBD_CopyO0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'CopyO0');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=||0|');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ren_ER_CopyO0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.R', 'CopyO0');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_TI_CopyO1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyO1');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_TI_CopyO1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyO1');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EBI_CopyO1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyO1');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EBI_CopyO1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyO1');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=0 xtmp=Yes');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EI_CopyO1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyO1');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EI_CopyO1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyO1');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Del_EBD_CopyO1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'CopyO1');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=O1|OA|101|OC1');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=O1|OA|101|OC1');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=O1|OA|101|OC1');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=O1|OA|101|OC1');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ren_ER_CopyO1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.R', 'CopyO1');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_TI_CopyO3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyO3');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_TI_CopyO3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyO3');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EBI_CopyO3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyO3');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EBI_CopyO3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyO3');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=0 xtmp=Yes');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EI_CopyO3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyO3');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EI_CopyO3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyO3');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Del_EBD_CopyO3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'CopyO3');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=O1|OA|101|OC1');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=O1|OA|101|OC1');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=O1|OA|101|OC1');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=O1|OA|101|OC1');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ren_ER_CopyO3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.R', 'CopyO3');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=No');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_TI_CopyT0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyT0');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_TI_CopyT0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyT0');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EBI_CopyT0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyT0');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EBI_CopyT0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyT0');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EI_CopyT0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyT0');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EI_CopyT0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyT0');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Del_EBD_CopyT0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'CopyT0');
        asserterror R.Delete(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ren_ER_CopyT0()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.R', 'CopyT0');
        asserterror R.Rename('A9');
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_TI_CopyT1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyT1');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_TI_CopyT1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyT1');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EBI_CopyT1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyT1');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EBI_CopyT1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyT1');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EI_CopyT1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyT1');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EI_CopyT1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyT1');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Del_EBD_CopyT1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'CopyT1');
        asserterror R.Delete(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ren_ER_CopyT1()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.R', 'CopyT1');
        asserterror R.Rename('A9');
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_TI_CopyT3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyT3');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_TI_CopyT3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyT3');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=3 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=3 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=3 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=3 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EBI_CopyT3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyT3');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EBI_CopyT3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyT3');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=3 xtmp=Yes');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=3 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=O1|OA|101|OC1 xn=3 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=3 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=3 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EI_CopyT3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyT3');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EI_CopyT3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyT3');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=O1|OA|101|OC1 xn=3 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=O1|OA|101|OC1 xn=3 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=3 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Del_EBD_CopyT3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'CopyT3');
        asserterror R.Delete(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ren_ER_CopyT3()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.R', 'CopyT3');
        asserterror R.Rename('A9');
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_TI_CopyS()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyS');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_TI_CopyS()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyS');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'T.I+ r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EBI_CopyS()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyS');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EBI_CopyS()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyS');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'E.BI+ r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('3', 'T.I r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EI_CopyS()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyS');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=2 xtmp=No');
        Observer.Expect('8', 'DB count=2');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EI_CopyS()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyS');
        R.Insert(true);
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        StoredTmp(R);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'E.BI r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('2', 'T.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('3', 'E.I r=A|NA|1|NC x=A|NA|1|NC xn=0 xtmp=Yes');
        Observer.Expect('4', 'E.I+ r=A|NA|1|NC x=||0| xn=0 xtmp=Yes');
        Observer.Expect('5', 'E.AI r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'P.X r=A|NA|1|NC x=||0| xn=1 xtmp=Yes');
        Observer.Expect('8', 'DB count=1');
        Observer.Expect('9', 'DB A|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Del_EBD_CopyS()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'CopyS');
        R.Delete(true);
        Log.AddText('REC ' + Log.Fmt(R));
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BD r=A|NA|1|NC x=A|NA|1|NC');
        Observer.Expect('2', 'E.BD+ r=A|NA|1|NC x=||0|');
        Observer.Expect('3', 'T.D r=A|NA|1|NC x=||0|');
        Observer.Expect('4', 'E.D r=A|NA|1|NC x=||0|');
        Observer.Expect('5', 'E.AD r=A|NA|1|NC x=||0|');
        Observer.Expect('6', 'REC A|NA|1|NC');
        Observer.Expect('7', 'DB count=3');
        Observer.Expect('8', 'DB B|NA|1|NC');
        Observer.Expect('9', 'DB C|NA|1|NC');
        Observer.Expect('10', 'DB S|SA|1|SC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ren_ER_CopyS()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.R', 'CopyS');
        R.Rename('A9');
        Log.AddText('REC ' + Log.Fmt(R));
        R.ReadX();
        Log.ReadKept('AFTER');
        Stored();
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'E.BR r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('2', 'T.R r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('3', 'E.R r=A9|NA|1|NC x=A|NA|1|NC xn=1 xtmp=No');
        Observer.Expect('4', 'E.R+ r=A9|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('5', 'E.AR r=A9|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('6', 'S.AR r=A9|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('7', 'REC A9|NA|1|NC');
        Observer.Expect('8', 'P.X r=A9|NA|1|NC x=||0| xn=1 xtmp=No');
        Observer.Expect('9', 'DB count=1');
        Observer.Expect('10', 'DB A9|NA|1|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_TI_CopyST()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyST');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_TI_CopyST()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('T.I', 'CopyST');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EBI_CopyST()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyST');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EBI_CopyST()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.BI', 'CopyST');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ins_EI_CopyST()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyST');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_InsTmp_EI_CopyST()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row" temporary;
    begin
        Initialize();
        R.Init();
        R.K := 'A';
        R.FldA := 'NA';
        R.FldB := 1;
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.I', 'CopyST');
        asserterror R.Insert(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Del_EBD_CopyST()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        SeedOther();
        Seed(R);
        SeedRow(R, 'B');
        SeedRow(R, 'C');
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetAct('E.BD', 'CopyST');
        asserterror R.Delete(true);
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G7_Ren_ER_CopyST()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "REC XOpBuf Row";
    begin
        Initialize();
        Seed(R);
        R.Get('A');
        R.FldC := 'NC';
        Log.Reset();
        Log.SetCountOn();
        Log.SetAct('E.R', 'CopyST');
        asserterror R.Rename('A9');
        Observer.ObserveError('copy');
        Observer.Expect('copy|text', 'The COPY function can only be used with the shareTable argument set to true if both records are temporary.');
        Observer.Expect('copy|code', 'Argument');
        Observer.Verify();
    end;

    [Test]
    procedure G8_Multi_none()
    var
        Observer: Codeunit "Probe Observer";
        M: Record "REC XOpBuf Multi";
    begin
        Initialize();
        M.Init();
        M.K := 'A';
        M.FldC := 'NC';
        Log.Reset();
        Log.SetAct2('none');
        M.Insert(true);
        M.Get('A');
        Log.AddText('DB ' + M.K + '|' + M.FldC);
        Flush(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('1', 'M.C.BI x=A|NC');
        Observer.Expect('2', 'M.T.I x=A|NC');
        Observer.Expect('3', 'M.A.I x=A|NC');
        Observer.Expect('4', 'M.A.I var=A|NC');
        Observer.Expect('5', 'M.C.I x=A|NC');
        Observer.Expect('6', 'M.C.I var=A|NC');
        Observer.Expect('7', 'M.D.AI x=A|NC');
        Observer.Expect('8', 'M.D.AI var=A|NC');
        Observer.Expect('9', 'DB A|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G8_Multi_TableWrites()
    var
        Observer: Codeunit "Probe Observer";
        M: Record "REC XOpBuf Multi";
    begin
        Initialize();
        M.Init();
        M.K := 'A';
        M.FldC := 'NC';
        Log.Reset();
        Log.SetAct2('TableWrites');
        M.Insert(true);
        M.Get('A');
        Log.AddText('DB ' + M.K + '|' + M.FldC);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'M.C.BI x=A|NC');
        Observer.Expect('2', 'M.T.I x=A|NC');
        Observer.Expect('3', 'M.T.I+ x=A|TW');
        Observer.Expect('4', 'M.A.I x=A|TW');
        Observer.Expect('5', 'M.A.I var=A|TW');
        Observer.Expect('6', 'M.C.I x=A|TW');
        Observer.Expect('7', 'M.C.I var=A|TW');
        Observer.Expect('8', 'M.D.AI x=A|TW');
        Observer.Expect('9', 'M.D.AI var=A|TW');
        Observer.Expect('10', 'DB A|NC');
        Observer.Verify();
    end;

    [Test]
    procedure G8_Multi_ExtAWrites()
    var
        Observer: Codeunit "Probe Observer";
        M: Record "REC XOpBuf Multi";
    begin
        Initialize();
        M.Init();
        M.K := 'A';
        M.FldC := 'NC';
        Log.Reset();
        Log.SetAct2('ExtAWrites');
        M.Insert(true);
        M.Get('A');
        Log.AddText('DB ' + M.K + '|' + M.FldC);
        Flush(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('1', 'M.C.BI x=A|NC');
        Observer.Expect('2', 'M.T.I x=A|NC');
        Observer.Expect('3', 'M.A.I x=A|NC');
        Observer.Expect('4', 'M.A.I+ x=A|XA');
        Observer.Expect('5', 'M.A.I var=A|XA');
        Observer.Expect('6', 'M.C.I x=A|XA');
        Observer.Expect('7', 'M.C.I var=A|XA');
        Observer.Expect('8', 'M.D.AI x=A|XA');
        Observer.Expect('9', 'M.D.AI var=A|XA');
        Observer.Expect('10', 'DB A|NC');
        Observer.Verify();
    end;
}
