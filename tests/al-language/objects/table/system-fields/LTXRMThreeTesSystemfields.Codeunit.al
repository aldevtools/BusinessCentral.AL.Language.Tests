// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecMsMultiThreeObjects.al (81750-81757) and XRecMsOrderObjects.al,
//   XRecMsOrderExtFile1.al to XRecMsOrderExtFile3.al (81800-81803)
// Probe (al-runner issues 6924, 9180, 9206): what xRec holds in the insert and delete triggers of a table with three table
//   extensions of one app, in the table's own OnInsert and OnDelete, in a local procedure of an extension (lp), in a table
//   procedure the triggers call (rp) and in OnBefore/OnAfter InsertEvent and DeleteEvent subscribers. Calls: Insert(true), Insert(),
//   Insert(false), Delete(true), Delete(), Delete(false), DeleteAll(true) without and with SetRange and SetFilter, DeleteAll(false);
//   an extension's OnBefore trigger that writes Rec, that assigns xRec := Rec, that writes a field of xRec; xRec.SystemId with and
//   without Insert(true, true); xRec's filters, key, order and filter groups read in the triggers (SetFilter, filter group 2,
//   descending, a key that is not declared) and in a table procedure; xRec.Count; ChangeCompany to another company; SetLoadFields;
//   TransferFields and := before the call; the call made by another table's OnInsert and OnDelete, by an event subscriber and by a
//   codeunit procedure; a temporary record inside a TryFunction; RecordRef.Insert(true) after Open and after GetTable,
//   RecordRef.Delete(true); TestPage.OpenNew. Review cells: the order of three extensions whose object id order (C 81801, B 81802,
//   A 81803), name order (A, B, C) and file order (B, A, C) all differ; Insert(true), Delete(true) and DeleteAll(true) on a plain
//   temporary record, with filters, key and order and with SystemId; Mark and MarkedOnly on Rec at Insert(true), Delete(true) and
//   DeleteAll(true); xRec.SystemId on Delete(true) after Get, on DeleteAll(true), on Insert(true) after a Get of another row and
//   after Get then Init.
// Facts (BC 27.5, 28.5 and 29.0 gave the same values): xRec in every insert and delete trigger is a copy of Rec as the caller
//   passed it (unsaved field changes included), taken once before the first OnBefore trigger. Order: Ext 1, 2, 3 OnBefore; the
//   table's OnInsert/OnDelete; Ext 1, 2, 3 OnInsert/OnDelete; Ext 1, 2, 3 OnAfter; event subscribers before and after all of them.
//   The extensions of one app run in ascending object id order, not in name order or file order (81801 C, 81802 B, 81803 A).
//   An extension that writes Rec does not change xRec; xRec := Rec and a write to an xRec field in one extension are seen by every
//   trigger after it (the table's, the other extensions', a local procedure's and a table procedure's xRec). xRec carries the
//   caller's filters, filter groups, key and order. xRec.SystemId is null on Insert(true) and equals Rec's on Insert(true, true),
//   on Delete and after := from a stored row. Insert(), Insert(false), Delete(), Delete(false) and DeleteAll(false) run no trigger,
//   only the event subscribers (RunTrigger = No).
//   Plain temporary record: the same trigger order and the same xRec content as a normal record, and nothing is written to the
//   table. Unlike a normal record, xRec of a temporary record does NOT carry the caller's filters, key or order (no filter, primary
//   key, ascending), while Rec does. xRec.SystemId and Rec.SystemId of a temporary Insert(true) are both null.
//   Marks: xRec carries MarkedOnly and the marks of Rec (xRec.MarkedOnly = Yes, xRec.Count = the number of marked rows; on Delete
//   xRec.Mark = Yes for the marked row, on Insert No for the new row). DeleteAll(true) with MarkedOnly deletes only the marked row.
//   SystemId: on Delete(true) after Get and on DeleteAll(true), xRec.SystemId equals Rec's, the stored row's id. On Insert(true)
//   after a Get of another row, xRec.SystemId is that other row's id while Rec already has a new, different id in every trigger.
//   Init clears SystemId: after Get then Init, xRec.SystemId is null and Rec has a new id.
// Not measured: Insert and Delete of a normal (not temporary) record inside a TryFunction (the test session runs with
//   DisableWriteInsideTryFunctions, so the write is an error before any trigger runs); Modify and Rename (other probes).
// BC versions: 27, 28, 29

codeunit 56849 "LT XRM Three Tes System-fields"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XRM Three Log";
        Subs: Codeunit "LT XRM Three Subs";

    local procedure Start()
    var
        Row: Record "LT XRM Three";
        Driver: Record "LT XRM Three Driver";
    begin
        Row.DeleteAll();
        Driver.DeleteAll();
        Log.Reset();
    end;

    local procedure SeedRow(EntryNo: Integer; Serial: Integer; Name: Text[30])
    var
        Row: Record "LT XRM Three";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := Serial;
        Row.Name := Name;
        Row.Insert(false);
    end;

    local procedure NewRow(var Row: Record "LT XRM Three"; EntryNo: Integer; Serial: Integer; Name: Text[30])
    begin
        Row.Init();
        Row."Entry No." := EntryNo;
        Row.Serial := Serial;
        Row.Name := Name;
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    [Test]
    procedure Insert_True_ThreeExt_SystemId()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        Log.SetMode('sid');
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l2', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l3', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l4', 'T.I r=1/42/A x=1/42/A rp=1/42/A xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l5', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l6', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l7', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l8', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l9', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l10', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=Yes rs0=No se=No sref=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_TrueWithSystemId_ThreeExt_SystemId()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
        Id: Guid;
    begin
        Start();
        Log.SetMode('sid');
        Id := CreateGuid();
        Log.SetRef(Id);
        NewRow(Row, 1, 42, 'A');
        Row.SystemId := Id;
        Row.Insert(true, true);
        ObserveLog(Observer);
        Observer.Observe('stored id is the given one', Format(Row.SystemId = Id));
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l2', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l3', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l4', 'T.I r=1/42/A x=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l5', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l6', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l7', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l8', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l9', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l10', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('stored id is the given one', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_Temporary_SystemId()
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "LT XRM Three" temporary;
    begin
        Start();
        Log.SetMode('sid');
        NewRow(TempRow, 1, 42, 'T');
        TempRow.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('temp row id null', Format(IsNullGuid(TempRow.SystemId)));
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xs0=Yes rs0=Yes se=Yes sref=Yes');
        Observer.Expect('l2', 'E2.BI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xs0=Yes rs0=Yes se=Yes sref=Yes');
        Observer.Expect('l3', 'E3.BI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xs0=Yes rs0=Yes se=Yes sref=Yes');
        Observer.Expect('l4', 'T.I r=1/42/T x=1/42/T rp=1/42/T xs0=Yes rs0=Yes se=Yes sref=Yes');
        Observer.Expect('l5', 'E1.I r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xs0=Yes rs0=Yes se=Yes sref=Yes');
        Observer.Expect('l6', 'E2.I r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xs0=Yes rs0=Yes se=Yes sref=Yes');
        Observer.Expect('l7', 'E3.I r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xs0=Yes rs0=Yes se=Yes sref=Yes');
        Observer.Expect('l8', 'E1.AI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xs0=Yes rs0=Yes se=Yes sref=Yes');
        Observer.Expect('l9', 'E2.AI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xs0=Yes rs0=Yes se=Yes sref=Yes');
        Observer.Expect('l10', 'E3.AI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xs0=Yes rs0=Yes se=Yes sref=Yes');
        Observer.Expect('temp row id null', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_AfterGet_SystemId()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(5, 45, 'D5');
        Row.Get(5);
        Log.SetMode('sid');
        Log.SetRef(Row.SystemId);
        Row.Name := 'CHG';
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l2', 'E2.BD r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l3', 'E3.BD r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l4', 'T.D r=5/45/CHG x=5/45/CHG rp=5/45/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l5', 'E1.D r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l6', 'E2.D r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l7', 'E3.D r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l8', 'E1.AD r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l9', 'E2.AD r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l10', 'E3.AD r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_AfterGetOtherRow_SystemId()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
        OldId: Guid;
    begin
        Start();
        SeedRow(9, 45, 'OLD');
        Row.Get(9);
        OldId := Row.SystemId;
        Log.SetMode('sid');
        Log.SetRef(OldId);
        Row."Entry No." := 1;
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('new row id differs from old', Format(Row.SystemId <> OldId));
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/45/OLD x=1/45/OLD lp=1/45/OLD rp=1/45/OLD xs0=No rs0=No se=No sref=Yes');
        Observer.Expect('l2', 'E2.BI r=1/45/OLD x=1/45/OLD lp=1/45/OLD rp=1/45/OLD xs0=No rs0=No se=No sref=Yes');
        Observer.Expect('l3', 'E3.BI r=1/45/OLD x=1/45/OLD lp=1/45/OLD rp=1/45/OLD xs0=No rs0=No se=No sref=Yes');
        Observer.Expect('l4', 'T.I r=1/45/OLD x=1/45/OLD rp=1/45/OLD xs0=No rs0=No se=No sref=Yes');
        Observer.Expect('l5', 'E1.I r=1/45/OLD x=1/45/OLD lp=1/45/OLD rp=1/45/OLD xs0=No rs0=No se=No sref=Yes');
        Observer.Expect('l6', 'E2.I r=1/45/OLD x=1/45/OLD lp=1/45/OLD rp=1/45/OLD xs0=No rs0=No se=No sref=Yes');
        Observer.Expect('l7', 'E3.I r=1/45/OLD x=1/45/OLD lp=1/45/OLD rp=1/45/OLD xs0=No rs0=No se=No sref=Yes');
        Observer.Expect('l8', 'E1.AI r=1/45/OLD x=1/45/OLD lp=1/45/OLD rp=1/45/OLD xs0=No rs0=No se=No sref=Yes');
        Observer.Expect('l9', 'E2.AI r=1/45/OLD x=1/45/OLD lp=1/45/OLD rp=1/45/OLD xs0=No rs0=No se=No sref=Yes');
        Observer.Expect('l10', 'E3.AI r=1/45/OLD x=1/45/OLD lp=1/45/OLD rp=1/45/OLD xs0=No rs0=No se=No sref=Yes');
        Observer.Expect('new row id differs from old', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_AfterGetThenInit_SystemId()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
        OldId: Guid;
    begin
        Start();
        SeedRow(9, 45, 'OLD');
        Row.Get(9);
        OldId := Row.SystemId;
        Row.Init();
        Observer.Observe('id after Init is old id', Format(Row.SystemId = OldId));
        Log.SetMode('sid');
        Log.SetRef(OldId);
        Row."Entry No." := 1;
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('id after Init is old id', 'No');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/0/ x=1/0/ lp=1/0/ rp=1/0/ xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l2', 'E2.BI r=1/0/ x=1/0/ lp=1/0/ rp=1/0/ xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l3', 'E3.BI r=1/0/ x=1/0/ lp=1/0/ rp=1/0/ xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l4', 'T.I r=1/0/ x=1/0/ rp=1/0/ xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l5', 'E1.I r=1/0/ x=1/0/ lp=1/0/ rp=1/0/ xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l6', 'E2.I r=1/0/ x=1/0/ lp=1/0/ rp=1/0/ xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l7', 'E3.I r=1/0/ x=1/0/ lp=1/0/ rp=1/0/ xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l8', 'E1.AI r=1/0/ x=1/0/ lp=1/0/ rp=1/0/ xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l9', 'E2.AI r=1/0/ x=1/0/ lp=1/0/ rp=1/0/ xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l10', 'E3.AI r=1/0/ x=1/0/ lp=1/0/ rp=1/0/ xs0=Yes rs0=No se=No sref=No');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_True_ThreeExt_SystemId()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
        Stored: Record "LT XRM Three";
    begin
        Start();
        SeedRow(5, 45, 'D5');
        Stored.Get(5);
        Log.SetMode('sid');
        Log.SetRef(Stored.SystemId);
        Row.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=5/45/D5 x=5/45/D5 lp=5/45/D5 rp=5/45/D5 xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l2', 'E2.BD r=5/45/D5 x=5/45/D5 lp=5/45/D5 rp=5/45/D5 xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l3', 'E3.BD r=5/45/D5 x=5/45/D5 lp=5/45/D5 rp=5/45/D5 xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l4', 'T.D r=5/45/D5 x=5/45/D5 rp=5/45/D5 xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l5', 'E1.D r=5/45/D5 x=5/45/D5 lp=5/45/D5 rp=5/45/D5 xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l6', 'E2.D r=5/45/D5 x=5/45/D5 lp=5/45/D5 rp=5/45/D5 xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l7', 'E3.D r=5/45/D5 x=5/45/D5 lp=5/45/D5 rp=5/45/D5 xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l8', 'E1.AD r=5/45/D5 x=5/45/D5 lp=5/45/D5 rp=5/45/D5 xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l9', 'E2.AD r=5/45/D5 x=5/45/D5 lp=5/45/D5 rp=5/45/D5 xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l10', 'E3.AD r=5/45/D5 x=5/45/D5 lp=5/45/D5 rp=5/45/D5 xs0=No rs0=No se=Yes sref=Yes');
        Observer.Verify();
    end;
}
