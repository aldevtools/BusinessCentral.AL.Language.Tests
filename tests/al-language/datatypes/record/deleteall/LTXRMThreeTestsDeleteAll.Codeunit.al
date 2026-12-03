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

codeunit 56848 "LT XRM Three Tests DeleteAll"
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

    // Lines FromLine to ToLine of the log: one test's observation must stay below the 1800 characters a failure message keeps.
    local procedure ObserveLogRange(var Observer: Codeunit "Probe Observer"; FromLine: Integer; ToLine: Integer)
    var
        i: Integer;
    begin
        for i := FromLine to ToLine do
            if i <= Log.Count() then
                Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    local procedure ObserveStored(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "LT XRM Three";
        Rows: Text;
    begin
        if Row.FindSet() then
            repeat
                Rows += Log.Fmt(Format(Row."Entry No."), Format(Row.Serial), Row.Name) + ';';
            until Row.Next() = 0;
        Observer.Observe('stored', Rows);
    end;

    [Test]
    procedure DeleteAll_True_ThreeExt_NoFilter()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(1, 10, 'A');
        SeedRow(2, 20, 'B');
        Row.DeleteAll(true);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'E1.BD r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l2', 'E2.BD r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l3', 'E3.BD r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l4', 'T.D r=1/10/A x=1/10/A rp=1/10/A');
        Observer.Expect('l5', 'E1.D r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l6', 'E2.D r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l7', 'E3.D r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l8', 'E1.AD r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l9', 'E2.AD r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l10', 'E3.AD r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l11', 'E1.BD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l12', 'E2.BD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l13', 'E3.BD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l14', 'T.D r=2/20/B x=2/20/B rp=2/20/B');
        Observer.Expect('l15', 'E1.D r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l16', 'E2.D r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l17', 'E3.D r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l18', 'E1.AD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l19', 'E2.AD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l20', 'E3.AD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_True_ThreeExt_SetRange()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(1, 10, 'A');
        SeedRow(2, 20, 'B');
        SeedRow(3, 30, 'C');
        Row.SetRange(Serial, 15, 35);
        Row.DeleteAll(true);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'E1.BD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l2', 'E2.BD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l3', 'E3.BD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l4', 'T.D r=2/20/B x=2/20/B rp=2/20/B');
        Observer.Expect('l5', 'E1.D r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l6', 'E2.D r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l7', 'E3.D r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l8', 'E1.AD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l9', 'E2.AD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l10', 'E3.AD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l11', 'E1.BD r=3/30/C x=3/30/C lp=3/30/C rp=3/30/C');
        Observer.Expect('l12', 'E2.BD r=3/30/C x=3/30/C lp=3/30/C rp=3/30/C');
        Observer.Expect('l13', 'E3.BD r=3/30/C x=3/30/C lp=3/30/C rp=3/30/C');
        Observer.Expect('l14', 'T.D r=3/30/C x=3/30/C rp=3/30/C');
        Observer.Expect('l15', 'E1.D r=3/30/C x=3/30/C lp=3/30/C rp=3/30/C');
        Observer.Expect('l16', 'E2.D r=3/30/C x=3/30/C lp=3/30/C rp=3/30/C');
        Observer.Expect('l17', 'E3.D r=3/30/C x=3/30/C lp=3/30/C rp=3/30/C');
        Observer.Expect('l18', 'E1.AD r=3/30/C x=3/30/C lp=3/30/C rp=3/30/C');
        Observer.Expect('l19', 'E2.AD r=3/30/C x=3/30/C lp=3/30/C rp=3/30/C');
        Observer.Expect('l20', 'E3.AD r=3/30/C x=3/30/C lp=3/30/C rp=3/30/C');
        Observer.Expect('stored', '1/10/A;');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_True_ThreeExt_SetFilter_Filters()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        // The first deleted row (lines 1 to 10); DeleteAll_True_ThreeExt_SetFilter_Filters_Row2 observes the second row.
        Start();
        SeedRow(1, 10, 'A');
        SeedRow(2, 20, 'BX');
        SeedRow(3, 30, 'BY');
        Log.SetMode('filters');
        Row.SetFilter(Name, 'B*');
        Row.DeleteAll(true);
        Observer.Observe('lines', Format(Log.Count()));
        ObserveLogRange(Observer, 1, 10);
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'E1.BD r=2/20/BX x=2/20/BX lp=2/20/BX rp=2/20/BX xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l2', 'E2.BD r=2/20/BX x=2/20/BX lp=2/20/BX rp=2/20/BX xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l3', 'E3.BD r=2/20/BX x=2/20/BX lp=2/20/BX rp=2/20/BX xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l4', 'T.D r=2/20/BX x=2/20/BX rp=2/20/BX xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes xg=0');
        Observer.Expect('l5', 'E1.D r=2/20/BX x=2/20/BX lp=2/20/BX rp=2/20/BX xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l6', 'E2.D r=2/20/BX x=2/20/BX lp=2/20/BX rp=2/20/BX xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l7', 'E3.D r=2/20/BX x=2/20/BX lp=2/20/BX rp=2/20/BX xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l8', 'E1.AD r=2/20/BX x=2/20/BX lp=2/20/BX rp=2/20/BX xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l9', 'E2.AD r=2/20/BX x=2/20/BX lp=2/20/BX rp=2/20/BX xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l10', 'E3.AD r=2/20/BX x=2/20/BX lp=2/20/BX rp=2/20/BX xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_True_ThreeExt_SetFilter_Filters_Row2()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        // Same call as DeleteAll_True_ThreeExt_SetFilter_Filters; the second deleted row (lines 11 to 20) and the stored rows.
        Start();
        SeedRow(1, 10, 'A');
        SeedRow(2, 20, 'BX');
        SeedRow(3, 30, 'BY');
        Log.SetMode('filters');
        Row.SetFilter(Name, 'B*');
        Row.DeleteAll(true);
        Observer.Observe('lines', Format(Log.Count()));
        ObserveLogRange(Observer, 11, 20);
        ObserveStored(Observer);
        Observer.Expect('lines', '20');
        Observer.Expect('l11', 'E1.BD r=3/30/BY x=3/30/BY lp=3/30/BY rp=3/30/BY xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l12', 'E2.BD r=3/30/BY x=3/30/BY lp=3/30/BY rp=3/30/BY xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l13', 'E3.BD r=3/30/BY x=3/30/BY lp=3/30/BY rp=3/30/BY xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l14', 'T.D r=3/30/BY x=3/30/BY rp=3/30/BY xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes xg=0');
        Observer.Expect('l15', 'E1.D r=3/30/BY x=3/30/BY lp=3/30/BY rp=3/30/BY xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l16', 'E2.D r=3/30/BY x=3/30/BY lp=3/30/BY rp=3/30/BY xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l17', 'E3.D r=3/30/BY x=3/30/BY lp=3/30/BY rp=3/30/BY xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l18', 'E1.AD r=3/30/BY x=3/30/BY lp=3/30/BY rp=3/30/BY xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l19', 'E2.AD r=3/30/BY x=3/30/BY lp=3/30/BY rp=3/30/BY xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l20', 'E3.AD r=3/30/BY x=3/30/BY lp=3/30/BY rp=3/30/BY xf=[Name: B*] rf=[Name: B*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('stored', '1/10/A;');
        Observer.Verify();
    end;


    [Test]
    procedure DeleteAll_False_ThreeExt_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(1, 10, 'A');
        SeedRow(2, 20, 'B');
        Log.SetSubs(true);
        Row.DeleteAll(false);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S.BD r=1/10/A rt=No rp=1/10/A');
        Observer.Expect('l2', 'S.AD r=1/10/A rt=No rp=1/10/A');
        Observer.Expect('l3', 'S.BD r=2/20/B rt=No rp=2/20/B');
        Observer.Expect('l4', 'S.AD r=2/20/B rt=No rp=2/20/B');
        Observer.Expect('stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_True_ThreeExt_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(1, 10, 'A');
        SeedRow(2, 20, 'B');
        Log.SetSubs(true);
        Row.DeleteAll(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '24');
        Observer.Expect('l1', 'S.BD r=1/10/A rt=Yes rp=1/10/A');
        Observer.Expect('l2', 'E1.BD r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l3', 'E2.BD r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l4', 'E3.BD r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l5', 'T.D r=1/10/A x=1/10/A rp=1/10/A');
        Observer.Expect('l6', 'E1.D r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l7', 'E2.D r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l8', 'E3.D r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l9', 'E1.AD r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l10', 'E2.AD r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l11', 'E3.AD r=1/10/A x=1/10/A lp=1/10/A rp=1/10/A');
        Observer.Expect('l12', 'S.AD r=1/10/A rt=Yes rp=1/10/A');
        Observer.Expect('l13', 'S.BD r=2/20/B rt=Yes rp=2/20/B');
        Observer.Expect('l14', 'E1.BD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l15', 'E2.BD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l16', 'E3.BD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l17', 'T.D r=2/20/B x=2/20/B rp=2/20/B');
        Observer.Expect('l18', 'E1.D r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l19', 'E2.D r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l20', 'E3.D r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l21', 'E1.AD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l22', 'E2.AD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l23', 'E3.AD r=2/20/B x=2/20/B lp=2/20/B rp=2/20/B');
        Observer.Expect('l24', 'S.AD r=2/20/B rt=Yes rp=2/20/B');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_True_ThreeExt_Temporary_SetRange()
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "LT XRM Three" temporary;
    begin
        Start();
        NewRow(TempRow, 1, 41, 'A');
        TempRow.Insert(false);
        NewRow(TempRow, 2, 42, 'B');
        TempRow.Insert(false);
        NewRow(TempRow, 3, 43, 'C');
        TempRow.Insert(false);
        TempRow.SetRange("Entry No.", 2, 3);
        TempRow.DeleteAll(true);
        ObserveLog(Observer);
        TempRow.Reset();
        Observer.Observe('temp rows', Format(TempRow.Count()));
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'E1.BD r=2/42/B x=2/42/B lp=2/42/B rp=2/42/B');
        Observer.Expect('l2', 'E2.BD r=2/42/B x=2/42/B lp=2/42/B rp=2/42/B');
        Observer.Expect('l3', 'E3.BD r=2/42/B x=2/42/B lp=2/42/B rp=2/42/B');
        Observer.Expect('l4', 'T.D r=2/42/B x=2/42/B rp=2/42/B');
        Observer.Expect('l5', 'E1.D r=2/42/B x=2/42/B lp=2/42/B rp=2/42/B');
        Observer.Expect('l6', 'E2.D r=2/42/B x=2/42/B lp=2/42/B rp=2/42/B');
        Observer.Expect('l7', 'E3.D r=2/42/B x=2/42/B lp=2/42/B rp=2/42/B');
        Observer.Expect('l8', 'E1.AD r=2/42/B x=2/42/B lp=2/42/B rp=2/42/B');
        Observer.Expect('l9', 'E2.AD r=2/42/B x=2/42/B lp=2/42/B rp=2/42/B');
        Observer.Expect('l10', 'E3.AD r=2/42/B x=2/42/B lp=2/42/B rp=2/42/B');
        Observer.Expect('l11', 'E1.BD r=3/43/C x=3/43/C lp=3/43/C rp=3/43/C');
        Observer.Expect('l12', 'E2.BD r=3/43/C x=3/43/C lp=3/43/C rp=3/43/C');
        Observer.Expect('l13', 'E3.BD r=3/43/C x=3/43/C lp=3/43/C rp=3/43/C');
        Observer.Expect('l14', 'T.D r=3/43/C x=3/43/C rp=3/43/C');
        Observer.Expect('l15', 'E1.D r=3/43/C x=3/43/C lp=3/43/C rp=3/43/C');
        Observer.Expect('l16', 'E2.D r=3/43/C x=3/43/C lp=3/43/C rp=3/43/C');
        Observer.Expect('l17', 'E3.D r=3/43/C x=3/43/C lp=3/43/C rp=3/43/C');
        Observer.Expect('l18', 'E1.AD r=3/43/C x=3/43/C lp=3/43/C rp=3/43/C');
        Observer.Expect('l19', 'E2.AD r=3/43/C x=3/43/C lp=3/43/C rp=3/43/C');
        Observer.Expect('l20', 'E3.AD r=3/43/C x=3/43/C lp=3/43/C rp=3/43/C');
        Observer.Expect('temp rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure DeleteAll_True_ThreeExt_MarkedOnly()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(5, 45, 'M5');
        SeedRow(6, 46, 'M6');
        SeedRow(7, 47, 'M7');
        Row.Get(6);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Log.SetMode('marks');
        Row.DeleteAll(true);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=6/46/M6 x=6/46/M6 lp=6/46/M6 rp=6/46/M6 xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=1 rc=1');
        Observer.Expect('l2', 'E2.BD r=6/46/M6 x=6/46/M6 lp=6/46/M6 rp=6/46/M6 xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=1 rc=1');
        Observer.Expect('l3', 'E3.BD r=6/46/M6 x=6/46/M6 lp=6/46/M6 rp=6/46/M6 xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=1 rc=1');
        Observer.Expect('l4', 'T.D r=6/46/M6 x=6/46/M6 rp=6/46/M6 xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=1 rc=1');
        Observer.Expect('l5', 'E1.D r=6/46/M6 x=6/46/M6 lp=6/46/M6 rp=6/46/M6 xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=1 rc=1');
        Observer.Expect('l6', 'E2.D r=6/46/M6 x=6/46/M6 lp=6/46/M6 rp=6/46/M6 xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=1 rc=1');
        Observer.Expect('l7', 'E3.D r=6/46/M6 x=6/46/M6 lp=6/46/M6 rp=6/46/M6 xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=1 rc=1');
        Observer.Expect('l8', 'E1.AD r=6/46/M6 x=6/46/M6 lp=6/46/M6 rp=6/46/M6 xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=0 rc=0');
        Observer.Expect('l9', 'E2.AD r=6/46/M6 x=6/46/M6 lp=6/46/M6 rp=6/46/M6 xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=0 rc=0');
        Observer.Expect('l10', 'E3.AD r=6/46/M6 x=6/46/M6 lp=6/46/M6 rp=6/46/M6 xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=0 rc=0');
        Observer.Expect('stored', '5/45/M5;7/47/M7;');
        Observer.Verify();
    end;
}
