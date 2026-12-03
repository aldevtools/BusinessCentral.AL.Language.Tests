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

codeunit 56847 "LT XRM Three Tests Delete"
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

    [TryFunction]
    local procedure TryDeleteTemp(var TempRow: Record "LT XRM Three" temporary)
    begin
        TempRow.Delete(true);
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
}
