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

codeunit 81758 "LT XRM Three Tests"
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
    procedure Insert_True_ThreeExt()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'T.I r=1/42/A x=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l10', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        Log.SetSubs(true);
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'S.BI r=1/42/A rt=Yes rp=1/42/A');
        Observer.Expect('l2', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'T.I r=1/42/A x=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l10', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l11', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l12', 'S.AI r=1/42/A rt=Yes rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_NoArg_ThreeExt_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        Log.SetSubs(true);
        NewRow(Row, 1, 42, 'A');
        Row.Insert();
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S.BI r=1/42/A rt=No rp=1/42/A');
        Observer.Expect('l2', 'S.AI r=1/42/A rt=No rp=1/42/A');
        Observer.Expect('stored', '1/42/A;');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_False_ThreeExt_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        Log.SetSubs(true);
        NewRow(Row, 1, 42, 'A');
        Row.Insert(false);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S.BI r=1/42/A rt=No rp=1/42/A');
        Observer.Expect('l2', 'S.AI r=1/42/A rt=No rp=1/42/A');
        Observer.Expect('stored', '1/42/A;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_AfterGetAssign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(1, 42, 'A');
        Row.Get(1);
        Row.Name := 'CHG';
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l2', 'E2.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l3', 'E3.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l4', 'T.D r=1/42/CHG x=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l5', 'E1.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l6', 'E2.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l7', 'E3.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l8', 'E1.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l9', 'E2.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l10', 'E3.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(1, 42, 'A');
        Log.SetSubs(true);
        Row.Get(1);
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'S.BD r=1/42/A rt=Yes rp=1/42/A');
        Observer.Expect('l2', 'E1.BD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'E2.BD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'E3.BD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'T.D r=1/42/A x=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'E1.D r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'E2.D r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'E3.D r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'E1.AD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l10', 'E2.AD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l11', 'E3.AD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l12', 'S.AD r=1/42/A rt=Yes rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_NoArg_ThreeExt_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(1, 42, 'A');
        Log.SetSubs(true);
        Row.Get(1);
        Row.Delete();
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S.BD r=1/42/A rt=No rp=1/42/A');
        Observer.Expect('l2', 'S.AD r=1/42/A rt=No rp=1/42/A');
        Observer.Expect('stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_False_ThreeExt_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(1, 42, 'A');
        Log.SetSubs(true);
        Row.Get(1);
        Row.Delete(false);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S.BD r=1/42/A rt=No rp=1/42/A');
        Observer.Expect('l2', 'S.AD r=1/42/A rt=No rp=1/42/A');
        Observer.Expect('stored', '');
        Observer.Verify();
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
    procedure Insert_True_ThreeExt_ExtWritesName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        Log.SetMode('extwrite');
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('caller', Log.Fmt(Format(Row."Entry No."), Format(Row.Serial), Row.Name));
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'E2.BI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'E3.BI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'T.I r=1/42/EXTW x=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'E1.I r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'E2.I r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'E3.I r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'E1.AI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'E2.AI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l10', 'E3.AI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('caller', '1/42/EXTW');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_ExtWritesName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(1, 42, 'A');
        Log.SetMode('extwrite');
        Row.Get(1);
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('caller', Log.Fmt(Format(Row."Entry No."), Format(Row.Serial), Row.Name));
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'E2.BD r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'E3.BD r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'T.D r=1/42/EXTW x=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'E1.D r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'E2.D r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'E3.D r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'E1.AD r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'E2.AD r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l10', 'E3.AD r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('caller', '1/42/EXTW');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_ExtAssignsXRecFromRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        Log.SetMode('assign');
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l2', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l3', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l4', 'T.I r=1/42/A x=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l5', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l6', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l7', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l8', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l9', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l10', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_ExtAssignsXRecFromRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(1, 42, 'A');
        Log.SetMode('assign');
        Row.Get(1);
        Log.SetRef(Row.SystemId);
        Row.Name := 'CHG';
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l2', 'E2.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l3', 'E3.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l4', 'T.D r=1/42/CHG x=1/42/CHG rp=1/42/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l5', 'E1.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l6', 'E2.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l7', 'E3.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l8', 'E1.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l9', 'E2.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Expect('l10', 'E3.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG xs0=No rs0=No se=Yes sref=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_ExtWritesXRecField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        Log.SetMode('xwrite');
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l2', 'E2.BI r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l3', 'E3.BI r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l4', 'T.I r=1/42/A x=1/42/XW rp=1/42/XW');
        Observer.Expect('l5', 'E1.I r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l6', 'E2.I r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l7', 'E3.I r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l8', 'E1.AI r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l9', 'E2.AI r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l10', 'E3.AI r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_ExtWritesXRecField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(1, 42, 'A');
        Log.SetMode('xwrite');
        Row.Get(1);
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l2', 'E2.BD r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l3', 'E3.BD r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l4', 'T.D r=1/42/A x=1/42/XW rp=1/42/XW');
        Observer.Expect('l5', 'E1.D r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l6', 'E2.D r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l7', 'E3.D r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l8', 'E1.AD r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l9', 'E2.AD r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l10', 'E3.AD r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Verify();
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
    procedure Insert_True_ThreeExt_TableProcReadsXRecView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(9, 45, 'OLD');
        Log.SetMode('pview');
        Row.SetRange(Serial, 40, 50);
        Row.SetCurrentKey(Name);
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|1]');
        Observer.Expect('l2', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|1]');
        Observer.Expect('l3', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|1]');
        Observer.Expect('l4', 'T.I r=1/42/A x=1/42/A rp=1/42/A[Serial: 40..50|Name|1]');
        Observer.Expect('l5', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|1]');
        Observer.Expect('l6', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|1]');
        Observer.Expect('l7', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|1]');
        Observer.Expect('l8', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|2]');
        Observer.Expect('l9', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|2]');
        Observer.Expect('l10', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|2]');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_TableProcReadsXRecView()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(1, 42, 'A');
        SeedRow(9, 45, 'OLD');
        Log.SetMode('pview');
        Row.SetRange(Serial, 40, 50);
        Row.SetCurrentKey(Name);
        Row.FindFirst();
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|2]');
        Observer.Expect('l2', 'E2.BD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|2]');
        Observer.Expect('l3', 'E3.BD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|2]');
        Observer.Expect('l4', 'T.D r=1/42/A x=1/42/A rp=1/42/A[Serial: 40..50|Name|2]');
        Observer.Expect('l5', 'E1.D r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|2]');
        Observer.Expect('l6', 'E2.D r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|2]');
        Observer.Expect('l7', 'E3.D r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|2]');
        Observer.Expect('l8', 'E1.AD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|1]');
        Observer.Expect('l9', 'E2.AD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|1]');
        Observer.Expect('l10', 'E3.AD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A[Serial: 40..50|Name|1]');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_XRecCount()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(9, 45, 'OLD');
        Log.SetMode('count');
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xc=1 rc=1');
        Observer.Expect('l2', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xc=1 rc=1');
        Observer.Expect('l3', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xc=1 rc=1');
        Observer.Expect('l4', 'T.I r=1/42/A x=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xc=1 rc=1');
        Observer.Expect('l6', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xc=1 rc=1');
        Observer.Expect('l7', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xc=1 rc=1');
        Observer.Expect('l8', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xc=2 rc=2');
        Observer.Expect('l9', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xc=2 rc=2');
        Observer.Expect('l10', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xc=2 rc=2');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_SetFilter_Filters()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        Log.SetMode('filters');
        Row.SetFilter(Serial, '>%1|%2', 40, 5);
        Row.SetFilter(Name, 'A*');
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: >40|5, Name: A*] rf=[Serial: >40|5, Name: A*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l2', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: >40|5, Name: A*] rf=[Serial: >40|5, Name: A*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l3', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: >40|5, Name: A*] rf=[Serial: >40|5, Name: A*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l4', 'T.I r=1/42/A x=1/42/A rp=1/42/A xf=[Serial: >40|5, Name: A*] rf=[Serial: >40|5, Name: A*] xk=Entry No. rk=Entry No. xa=Yes xg=0');
        Observer.Expect('l5', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: >40|5, Name: A*] rf=[Serial: >40|5, Name: A*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l6', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: >40|5, Name: A*] rf=[Serial: >40|5, Name: A*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l7', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: >40|5, Name: A*] rf=[Serial: >40|5, Name: A*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l8', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: >40|5, Name: A*] rf=[Serial: >40|5, Name: A*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l9', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: >40|5, Name: A*] rf=[Serial: >40|5, Name: A*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l10', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: >40|5, Name: A*] rf=[Serial: >40|5, Name: A*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Verify();
    end;


    [Test]
    procedure Insert_True_ThreeExt_FilterGroup2_Filters()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        Log.SetMode('filters');
        Row.FilterGroup(2);
        Row.SetRange(Serial, 40, 50);
        Row.FilterGroup(0);
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l2', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l3', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l4', 'T.I r=1/42/A x=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes xg=0');
        Observer.Expect('l5', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l6', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l7', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l8', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l9', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l10', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Verify();
    end;


    [Test]
    procedure Insert_True_ThreeExt_LeftInFilterGroup2_Filters()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        Log.SetMode('filters');
        Row.FilterGroup(2);
        Row.SetRange(Serial, 40, 50);
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=2 rg=2 x2=[Serial: 40..50]');
        Observer.Expect('l2', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=2 rg=2 x2=[Serial: 40..50]');
        Observer.Expect('l3', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=2 rg=2 x2=[Serial: 40..50]');
        Observer.Expect('l4', 'T.I r=1/42/A x=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Entry No. rk=Entry No. xa=Yes xg=2');
        Observer.Expect('l5', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=2 rg=2 x2=[Serial: 40..50]');
        Observer.Expect('l6', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=2 rg=2 x2=[Serial: 40..50]');
        Observer.Expect('l7', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=2 rg=2 x2=[Serial: 40..50]');
        Observer.Expect('l8', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=2 rg=2 x2=[Serial: 40..50]');
        Observer.Expect('l9', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=2 rg=2 x2=[Serial: 40..50]');
        Observer.Expect('l10', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=2 rg=2 x2=[Serial: 40..50]');
        Observer.Verify();
    end;


    [Test]
    procedure Insert_True_ThreeExt_Descending_Filters()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        Log.SetMode('filters');
        Row.SetCurrentKey(Name);
        Row.Ascending(false);
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Name rk=Name xa=No ra=No xg=0 rg=0 x2=[]');
        Observer.Expect('l2', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Name rk=Name xa=No ra=No xg=0 rg=0 x2=[]');
        Observer.Expect('l3', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Name rk=Name xa=No ra=No xg=0 rg=0 x2=[]');
        Observer.Expect('l4', 'T.I r=1/42/A x=1/42/A rp=1/42/A xf=[] rf=[] xk=Name rk=Name xa=No xg=0');
        Observer.Expect('l5', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Name rk=Name xa=No ra=No xg=0 rg=0 x2=[]');
        Observer.Expect('l6', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Name rk=Name xa=No ra=No xg=0 rg=0 x2=[]');
        Observer.Expect('l7', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Name rk=Name xa=No ra=No xg=0 rg=0 x2=[]');
        Observer.Expect('l8', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Name rk=Name xa=No ra=No xg=0 rg=0 x2=[]');
        Observer.Expect('l9', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Name rk=Name xa=No ra=No xg=0 rg=0 x2=[]');
        Observer.Expect('l10', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Name rk=Name xa=No ra=No xg=0 rg=0 x2=[]');
        Observer.Verify();
    end;


    [Test]
    procedure Insert_True_ThreeExt_KeyNotDeclared_Filters()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        Log.SetMode('filters');
        Row.SetCurrentKey(Serial);
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Serial rk=Serial xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l2', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Serial rk=Serial xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l3', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Serial rk=Serial xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l4', 'T.I r=1/42/A x=1/42/A rp=1/42/A xf=[] rf=[] xk=Serial rk=Serial xa=Yes xg=0');
        Observer.Expect('l5', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Serial rk=Serial xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l6', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Serial rk=Serial xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l7', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Serial rk=Serial xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l8', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Serial rk=Serial xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l9', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Serial rk=Serial xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l10', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Serial rk=Serial xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Verify();
    end;


    [Test]
    procedure Delete_True_ThreeExt_FilterGroup2_Filters()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(1, 42, 'A');
        Log.SetMode('filters');
        Row.FilterGroup(2);
        Row.SetRange(Serial, 40, 50);
        Row.FilterGroup(0);
        Row.FindFirst();
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l2', 'E2.BD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l3', 'E3.BD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l4', 'T.D r=1/42/A x=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes xg=0');
        Observer.Expect('l5', 'E1.D r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l6', 'E2.D r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l7', 'E3.D r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l8', 'E1.AD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l9', 'E2.AD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Expect('l10', 'E3.AD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[] rf=[] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[Serial: 40..50]');
        Observer.Verify();
    end;


    local procedure OtherCompany(var Name: Text[30]): Boolean
    var
        Company: Record Company;
    begin
        Company.SetFilter(Name, '<>%1', CompanyName());
        if not Company.FindFirst() then
            exit(false);
        Name := CopyStr(Company.Name, 1, MaxStrLen(Name));
        exit(true);
    end;

    [Test]
    procedure Insert_True_ThreeExt_ChangeCompanyOther()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
        Here: Record "LT XRM Three";
        Other: Text[30];
    begin
        Start();
        Observer.Observe('other company', Format(OtherCompany(Other)));
        Row.ChangeCompany(Other);
        Row.DeleteAll();
        Log.SetSubs(true);
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('stored there', Format(Row.Get(1)));
        Observer.Observe('stored here', Format(Here.Get(1)));
        Observer.Expect('other company', 'Yes');
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'S.BI r=1/42/A rt=Yes rp=1/42/A');
        Observer.Expect('l2', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'T.I r=1/42/A x=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l10', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l11', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l12', 'S.AI r=1/42/A rt=Yes rp=1/42/A');
        Observer.Expect('stored there', 'Yes');
        Observer.Expect('stored here', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_ChangeCompanyOther()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
        Other: Text[30];
    begin
        Start();
        Observer.Observe('other company', Format(OtherCompany(Other)));
        Row.ChangeCompany(Other);
        Row.DeleteAll();
        NewRow(Row, 1, 42, 'A');
        Row.Insert(false);
        Log.SetSubs(true);
        Row.Get(1);
        Row.Name := 'CHG';
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('stored there', Format(Row.Get(1)));
        Observer.Expect('other company', 'Yes');
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'S.BD r=1/42/CHG rt=Yes rp=1/42/CHG');
        Observer.Expect('l2', 'E1.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l3', 'E2.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l4', 'E3.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l5', 'T.D r=1/42/CHG x=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l6', 'E1.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l7', 'E2.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l8', 'E3.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l9', 'E1.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l10', 'E2.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l11', 'E3.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l12', 'S.AD r=1/42/CHG rt=Yes rp=1/42/CHG');
        Observer.Expect('stored there', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_SetLoadFieldsName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(1, 42, 'A');
        Row.SetLoadFields(Name);
        Row.Get(1);
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'E2.BD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'E3.BD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'T.D r=1/42/A x=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'E1.D r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'E2.D r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'E3.D r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'E1.AD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'E2.AD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l10', 'E3.AD r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_SetLoadFieldsName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        Row.SetLoadFields(Name);
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'T.I r=1/42/A x=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l10', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_AfterTransferFields()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
        Driver: Record "LT XRM Three Driver";
    begin
        Start();
        Driver."Entry No." := 1;
        Driver.Serial := 42;
        Driver.Name := 'TF';
        Driver.Insert(false);
        Driver.Get(1);
        Log.SetMode('sid');
        Log.SetRef(Driver.SystemId);
        Row.TransferFields(Driver);
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/TF x=1/42/TF lp=1/42/TF rp=1/42/TF xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l2', 'E2.BI r=1/42/TF x=1/42/TF lp=1/42/TF rp=1/42/TF xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l3', 'E3.BI r=1/42/TF x=1/42/TF lp=1/42/TF rp=1/42/TF xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l4', 'T.I r=1/42/TF x=1/42/TF rp=1/42/TF xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l5', 'E1.I r=1/42/TF x=1/42/TF lp=1/42/TF rp=1/42/TF xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l6', 'E2.I r=1/42/TF x=1/42/TF lp=1/42/TF rp=1/42/TF xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l7', 'E3.I r=1/42/TF x=1/42/TF lp=1/42/TF rp=1/42/TF xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l8', 'E1.AI r=1/42/TF x=1/42/TF lp=1/42/TF rp=1/42/TF xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l9', 'E2.AI r=1/42/TF x=1/42/TF lp=1/42/TF rp=1/42/TF xs0=Yes rs0=No se=No sref=No');
        Observer.Expect('l10', 'E3.AI r=1/42/TF x=1/42/TF lp=1/42/TF rp=1/42/TF xs0=Yes rs0=No se=No sref=No');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_AfterAssignFromStoredRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
        Stored: Record "LT XRM Three";
    begin
        Start();
        SeedRow(9, 45, 'OLD');
        Stored.Get(9);
        Log.SetMode('sid');
        Log.SetRef(Stored.SystemId);
        Row := Stored;
        Row."Entry No." := 1;
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('new id differs', Format(Row.SystemId <> Stored.SystemId));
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
        Observer.Expect('new id differs', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_FromTableOnInsert()
    var
        Observer: Codeunit "Probe Observer";
        Driver: Record "LT XRM Three Driver";
    begin
        Start();
        Driver."Entry No." := 1;
        Driver.Serial := 42;
        Driver.Name := 'DRV';
        Driver.Insert(true);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l2', 'E2.BI r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l3', 'E3.BI r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l4', 'T.I r=1/42/DRV x=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l5', 'E1.I r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l6', 'E2.I r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l7', 'E3.I r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l8', 'E1.AI r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l9', 'E2.AI r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l10', 'E3.AI r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('stored', '1/42/DRV;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_FromTableOnDelete()
    var
        Observer: Codeunit "Probe Observer";
        Driver: Record "LT XRM Three Driver";
    begin
        Start();
        SeedRow(1, 42, 'A');
        Driver."Entry No." := 1;
        Driver.Name := 'DRV';
        Driver.Insert(false);
        Driver.Delete(true);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l2', 'E2.BD r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l3', 'E3.BD r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l4', 'T.D r=1/42/DRV x=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l5', 'E1.D r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l6', 'E2.D r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l7', 'E3.D r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l8', 'E1.AD r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l9', 'E2.AD r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('l10', 'E3.AD r=1/42/DRV x=1/42/DRV lp=1/42/DRV rp=1/42/DRV');
        Observer.Expect('stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_FromEventSubscriber()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Subs.OnRowRequest(1, 42, 'SUB', false);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l2', 'E2.BI r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l3', 'E3.BI r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l4', 'T.I r=1/42/SUB x=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l5', 'E1.I r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l6', 'E2.I r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l7', 'E3.I r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l8', 'E1.AI r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l9', 'E2.AI r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l10', 'E3.AI r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('stored', '1/42/SUB;');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_FromEventSubscriber()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        SeedRow(1, 42, 'A');
        Subs.OnRowRequest(1, 0, 'SUB', true);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l2', 'E2.BD r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l3', 'E3.BD r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l4', 'T.D r=1/42/SUB x=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l5', 'E1.D r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l6', 'E2.D r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l7', 'E3.D r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l8', 'E1.AD r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l9', 'E2.AD r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('l10', 'E3.AD r=1/42/SUB x=1/42/SUB lp=1/42/SUB rp=1/42/SUB');
        Observer.Expect('stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_FromCodeunitProcedure()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        Subs.InsertRow(1, 42, 'PROC');
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/PROC x=1/42/PROC lp=1/42/PROC rp=1/42/PROC');
        Observer.Expect('l2', 'E2.BI r=1/42/PROC x=1/42/PROC lp=1/42/PROC rp=1/42/PROC');
        Observer.Expect('l3', 'E3.BI r=1/42/PROC x=1/42/PROC lp=1/42/PROC rp=1/42/PROC');
        Observer.Expect('l4', 'T.I r=1/42/PROC x=1/42/PROC rp=1/42/PROC');
        Observer.Expect('l5', 'E1.I r=1/42/PROC x=1/42/PROC lp=1/42/PROC rp=1/42/PROC');
        Observer.Expect('l6', 'E2.I r=1/42/PROC x=1/42/PROC lp=1/42/PROC rp=1/42/PROC');
        Observer.Expect('l7', 'E3.I r=1/42/PROC x=1/42/PROC lp=1/42/PROC rp=1/42/PROC');
        Observer.Expect('l8', 'E1.AI r=1/42/PROC x=1/42/PROC lp=1/42/PROC rp=1/42/PROC');
        Observer.Expect('l9', 'E2.AI r=1/42/PROC x=1/42/PROC lp=1/42/PROC rp=1/42/PROC');
        Observer.Expect('l10', 'E3.AI r=1/42/PROC x=1/42/PROC lp=1/42/PROC rp=1/42/PROC');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryInsertTemp(var TempRow: Record "LT XRM Three" temporary)
    begin
        TempRow.Insert(true);
    end;

    [TryFunction]
    local procedure TryDeleteTemp(var TempRow: Record "LT XRM Three" temporary)
    begin
        TempRow.Delete(true);
    end;

    [Test]
    procedure Insert_True_ThreeExt_TemporaryInTryFunction()
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "LT XRM Three" temporary;
    begin
        Start();
        NewRow(TempRow, 1, 42, 'T');
        Observer.Observe('try', Format(TryInsertTemp(TempRow)));
        ObserveLog(Observer);
        Observer.Observe('temp rows', Format(TempRow.Count()));
        Observer.Expect('try', 'Yes');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l2', 'E2.BI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l3', 'E3.BI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l4', 'T.I r=1/42/T x=1/42/T rp=1/42/T');
        Observer.Expect('l5', 'E1.I r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l6', 'E2.I r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l7', 'E3.I r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l8', 'E1.AI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l9', 'E2.AI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l10', 'E3.AI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('temp rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_TemporaryInTryFunction()
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "LT XRM Three" temporary;
    begin
        Start();
        NewRow(TempRow, 1, 42, 'T');
        TempRow.Insert(false);
        TempRow.Name := 'CHG';
        Observer.Observe('try', Format(TryDeleteTemp(TempRow)));
        ObserveLog(Observer);
        Observer.Observe('temp rows', Format(TempRow.Count()));
        Observer.Expect('try', 'Yes');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l2', 'E2.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l3', 'E3.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l4', 'T.D r=1/42/CHG x=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l5', 'E1.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l6', 'E2.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l7', 'E3.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l8', 'E1.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l9', 'E2.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l10', 'E3.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('temp rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_RecordRefOpen()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
    begin
        Start();
        RecRef.Open(Database::"LT XRM Three");
        RecRef.Init();
        RecRef.Field(1).Value := 1;
        RecRef.Field(2).Value := 42;
        RecRef.Field(3).Value := 'R';
        RecRef.Insert(true);
        RecRef.Close();
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/R x=1/42/R lp=1/42/R rp=1/42/R');
        Observer.Expect('l2', 'E2.BI r=1/42/R x=1/42/R lp=1/42/R rp=1/42/R');
        Observer.Expect('l3', 'E3.BI r=1/42/R x=1/42/R lp=1/42/R rp=1/42/R');
        Observer.Expect('l4', 'T.I r=1/42/R x=1/42/R rp=1/42/R');
        Observer.Expect('l5', 'E1.I r=1/42/R x=1/42/R lp=1/42/R rp=1/42/R');
        Observer.Expect('l6', 'E2.I r=1/42/R x=1/42/R lp=1/42/R rp=1/42/R');
        Observer.Expect('l7', 'E3.I r=1/42/R x=1/42/R lp=1/42/R rp=1/42/R');
        Observer.Expect('l8', 'E1.AI r=1/42/R x=1/42/R lp=1/42/R rp=1/42/R');
        Observer.Expect('l9', 'E2.AI r=1/42/R x=1/42/R lp=1/42/R rp=1/42/R');
        Observer.Expect('l10', 'E3.AI r=1/42/R x=1/42/R lp=1/42/R rp=1/42/R');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_RecordRefGetTable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
        RecRef: RecordRef;
    begin
        Start();
        NewRow(Row, 1, 42, 'G');
        RecRef.GetTable(Row);
        RecRef.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l2', 'E2.BI r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l3', 'E3.BI r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l4', 'T.I r=1/42/G x=1/42/G rp=1/42/G');
        Observer.Expect('l5', 'E1.I r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l6', 'E2.I r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l7', 'E3.I r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l8', 'E1.AI r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l9', 'E2.AI r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Expect('l10', 'E3.AI r=1/42/G x=1/42/G lp=1/42/G rp=1/42/G');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        RecRef: RecordRef;
    begin
        Start();
        SeedRow(1, 42, 'A');
        RecRef.Open(Database::"LT XRM Three");
        RecRef.Field(1).SetRange(1);
        RecRef.FindFirst();
        RecRef.Field(3).Value := 'CHG';
        RecRef.Delete(true);
        RecRef.Close();
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l2', 'E2.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l3', 'E3.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l4', 'T.D r=1/42/CHG x=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l5', 'E1.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l6', 'E2.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l7', 'E3.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l8', 'E1.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l9', 'E2.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l10', 'E3.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ThreeExt_TestPageOpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XRM Three Card";
    begin
        Start();
        Card.OpenNew();
        Card."Entry No.".SetValue(5);
        Card.Serial.SetValue(42);
        Card.Name.SetValue('P');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l2', 'E2.BI r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l3', 'E3.BI r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l4', 'T.I r=5/0/ x=0/0/ rp=0/0/');
        Observer.Expect('l5', 'E1.I r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l6', 'E2.I r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l7', 'E3.I r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l8', 'E1.AI r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l9', 'E2.AI r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('l10', 'E3.AI r=5/0/ x=0/0/ lp=0/0/ rp=0/0/');
        Observer.Expect('stored', '5/42/P;');
        Observer.Verify();
    end;

    // Cells added in review round 1: trigger order of three extensions whose object id, object name and file order differ
    // ("LT XRM Order", XRecMsOrderObjects.al); plain temporary records; marks; xRec.SystemId on Delete and after Get.

    [Test]
    procedure Insert_True_OrderExts_IdNameFileDiffer()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Order";
    begin
        Row.DeleteAll();
        Log.Reset();
        Row.Init();
        Row."Entry No." := 1;
        Row.Name := 'N';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'C.BI x=N');
        Observer.Expect('l2', 'B.BI x=N');
        Observer.Expect('l3', 'A.BI x=N');
        Observer.Expect('l4', 'T.I x=N');
        Observer.Expect('l5', 'C.I x=N');
        Observer.Expect('l6', 'B.I x=N');
        Observer.Expect('l7', 'A.I x=N');
        Observer.Expect('l8', 'C.AI x=N');
        Observer.Expect('l9', 'B.AI x=N');
        Observer.Expect('l10', 'A.AI x=N');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_OrderExts_IdNameFileDiffer()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Order";
    begin
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Name := 'N';
        Row.Insert(false);
        Log.Reset();
        Row.Get(1);
        Row.Name := 'CHG';
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'C.BD x=CHG');
        Observer.Expect('l2', 'B.BD x=CHG');
        Observer.Expect('l3', 'A.BD x=CHG');
        Observer.Expect('l4', 'T.D x=CHG');
        Observer.Expect('l5', 'C.D x=CHG');
        Observer.Expect('l6', 'B.D x=CHG');
        Observer.Expect('l7', 'A.D x=CHG');
        Observer.Expect('l8', 'C.AD x=CHG');
        Observer.Expect('l9', 'B.AD x=CHG');
        Observer.Expect('l10', 'A.AD x=CHG');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_True_ThreeExt_Temporary()
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "LT XRM Three" temporary;
    begin
        Start();
        NewRow(TempRow, 1, 42, 'T');
        TempRow.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('temp rows', Format(TempRow.Count()));
        ObserveStored(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l2', 'E2.BI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l3', 'E3.BI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l4', 'T.I r=1/42/T x=1/42/T rp=1/42/T');
        Observer.Expect('l5', 'E1.I r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l6', 'E2.I r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l7', 'E3.I r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l8', 'E1.AI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l9', 'E2.AI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('l10', 'E3.AI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T');
        Observer.Expect('temp rows', '1');
        Observer.Expect('stored', '');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_Temporary()
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "LT XRM Three" temporary;
    begin
        Start();
        NewRow(TempRow, 1, 42, 'T');
        TempRow.Insert(false);
        TempRow.Get(1);
        TempRow.Name := 'CHG';
        TempRow.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('temp rows', Format(TempRow.Count()));
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l2', 'E2.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l3', 'E3.BD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l4', 'T.D r=1/42/CHG x=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l5', 'E1.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l6', 'E2.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l7', 'E3.D r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l8', 'E1.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l9', 'E2.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('l10', 'E3.AD r=1/42/CHG x=1/42/CHG lp=1/42/CHG rp=1/42/CHG');
        Observer.Expect('temp rows', '0');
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
    procedure Insert_True_ThreeExt_Temporary_Filters()
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "LT XRM Three" temporary;
    begin
        Start();
        Log.SetMode('filters');
        TempRow.SetCurrentKey(Name);
        TempRow.Ascending(false);
        TempRow.SetFilter(Name, 'T*');
        NewRow(TempRow, 1, 42, 'T');
        TempRow.Insert(true);
        Observer.Observe('lines', Format(Log.Count()));
        ObserveLogRange(Observer, 1, 5);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xf=[] rf=[Name: T*] xk=Entry No. rk=Name xa=Yes ra=No xg=0 rg=0 x2=[]');
        Observer.Expect('l2', 'E2.BI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xf=[] rf=[Name: T*] xk=Entry No. rk=Name xa=Yes ra=No xg=0 rg=0 x2=[]');
        Observer.Expect('l3', 'E3.BI r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xf=[] rf=[Name: T*] xk=Entry No. rk=Name xa=Yes ra=No xg=0 rg=0 x2=[]');
        Observer.Expect('l4', 'T.I r=1/42/T x=1/42/T rp=1/42/T xf=[] rf=[Name: T*] xk=Entry No. rk=Name xa=Yes xg=0');
        Observer.Expect('l5', 'E1.I r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xf=[] rf=[Name: T*] xk=Entry No. rk=Name xa=Yes ra=No xg=0 rg=0 x2=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_Temporary_Filters()
    var
        Observer: Codeunit "Probe Observer";
        TempRow: Record "LT XRM Three" temporary;
    begin
        Start();
        NewRow(TempRow, 1, 42, 'T');
        TempRow.Insert(false);
        Log.SetMode('filters');
        TempRow.SetFilter(Name, 'T*');
        TempRow.FindFirst();
        TempRow.Delete(true);
        Observer.Observe('lines', Format(Log.Count()));
        ObserveLogRange(Observer, 1, 5);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xf=[] rf=[Name: T*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l2', 'E2.BD r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xf=[] rf=[Name: T*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l3', 'E3.BD r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xf=[] rf=[Name: T*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l4', 'T.D r=1/42/T x=1/42/T rp=1/42/T xf=[] rf=[Name: T*] xk=Entry No. rk=Entry No. xa=Yes xg=0');
        Observer.Expect('l5', 'E1.D r=1/42/T x=1/42/T lp=1/42/T rp=1/42/T xf=[] rf=[Name: T*] xk=Entry No. rk=Entry No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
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
    procedure Insert_True_ThreeExt_Marks()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(5, 45, 'M5');
        SeedRow(6, 46, 'M6');
        Row.Get(5);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Log.SetMode('marks');
        NewRow(Row, 1, 42, 'A');
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('rec marked only after', Format(Row.MarkedOnly()));
        Observer.Observe('rec count after', Format(Row.Count()));
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xmo=Yes rmo=Yes xmk=No rmk=No xc=1 rc=1');
        Observer.Expect('l2', 'E2.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xmo=Yes rmo=Yes xmk=No rmk=No xc=1 rc=1');
        Observer.Expect('l3', 'E3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xmo=Yes rmo=Yes xmk=No rmk=No xc=1 rc=1');
        Observer.Expect('l4', 'T.I r=1/42/A x=1/42/A rp=1/42/A xmo=Yes rmo=Yes xmk=No rmk=No xc=1 rc=1');
        Observer.Expect('l5', 'E1.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xmo=Yes rmo=Yes xmk=No rmk=No xc=1 rc=1');
        Observer.Expect('l6', 'E2.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xmo=Yes rmo=Yes xmk=No rmk=No xc=1 rc=1');
        Observer.Expect('l7', 'E3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xmo=Yes rmo=Yes xmk=No rmk=No xc=1 rc=1');
        Observer.Expect('l8', 'E1.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xmo=Yes rmo=Yes xmk=No rmk=No xc=1 rc=1');
        Observer.Expect('l9', 'E2.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xmo=Yes rmo=Yes xmk=No rmk=No xc=1 rc=1');
        Observer.Expect('l10', 'E3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xmo=Yes rmo=Yes xmk=No rmk=No xc=1 rc=1');
        Observer.Expect('rec marked only after', 'Yes');
        Observer.Expect('rec count after', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_True_ThreeExt_Marks()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRM Three";
    begin
        Start();
        SeedRow(5, 45, 'M5');
        SeedRow(6, 46, 'M6');
        SeedRow(7, 47, 'M7');
        Row.Get(5);
        Row.Mark(true);
        Row.Get(6);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Log.SetMode('marks');
        Row.Get(5);
        Row.Name := 'CHG';
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Observe('rec count after', Format(Row.Count()));
        ObserveStored(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'E1.BD r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=2 rc=2');
        Observer.Expect('l2', 'E2.BD r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=2 rc=2');
        Observer.Expect('l3', 'E3.BD r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=2 rc=2');
        Observer.Expect('l4', 'T.D r=5/45/CHG x=5/45/CHG rp=5/45/CHG xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=2 rc=2');
        Observer.Expect('l5', 'E1.D r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=2 rc=2');
        Observer.Expect('l6', 'E2.D r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=2 rc=2');
        Observer.Expect('l7', 'E3.D r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=2 rc=2');
        Observer.Expect('l8', 'E1.AD r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=1 rc=1');
        Observer.Expect('l9', 'E2.AD r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=1 rc=1');
        Observer.Expect('l10', 'E3.AD r=5/45/CHG x=5/45/CHG lp=5/45/CHG rp=5/45/CHG xmo=Yes rmo=Yes xmk=Yes rmk=Yes xc=1 rc=1');
        Observer.Expect('rec count after', '1');
        Observer.Expect('stored', '6/46/M6;7/47/M7;');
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
