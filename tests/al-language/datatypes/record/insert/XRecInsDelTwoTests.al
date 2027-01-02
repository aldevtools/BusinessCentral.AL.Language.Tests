// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecInsDelObjects.al (76385, 76386, 76389, 76392, 76393)
// Probe (al-runner issues 9180 and 9206): what xRec holds when two table extensions of one table both declare the insert and delete
//   triggers: in each extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete, in a local
//   procedure of the extension, through the table procedure ReadXRec, and in the table's own OnInsert and OnDelete after the
//   OnBefore trigger of the extensions (and of OnBefore event subscribers) changed Rec. Each shape on a normal and a temporary
//   record, with Insert(true) and Insert(false), Delete(true) and Delete(false), after Init, Get, an assignment and Validate.
// Facts: in every insert and delete trigger of the table, of each table extension, in a local procedure of an extension, in a table
//   procedure they call and in OnBefore/OnAfter Insert/Delete event subscribers (Rec.ReadXRec()), xRec holds the record as it was at the
//   Insert or Delete call (the caller's buffer, not the stored row), also after Init, Get, an assignment, Validate, Clear + Validate and
//   an earlier Modify on the same variable. A change that an OnBefore trigger or subscriber makes to Rec is not in xRec: the table's
//   own OnInsert/OnDelete and the later triggers see Rec changed and xRec at the call. xRec.SystemId is empty on Insert(true) of an
//   Init'ed record (measured in XRecInsDelTests.al only; other SystemId shapes: XRecMsMultiThreeTests.al, corpus PR 1802). xRec
//   carries Rec's filters, marks and current key, xRec.Count equals Rec.Count. Same on temporary records and after ChangeCompany. With two extensions
//   the order is every extension's OnBefore trigger, the table's trigger, then every extension's OnInsert/OnDelete, then OnAfter.
//   Insert(false) and Delete(false) run no trigger but the OnBefore/OnAfter events with RunTrigger false. The same on BC 27.5, 28.5 and 29.0.
// Not measured: see the list in XRecInsDelTests.al. Three extensions, extension order and extensions in several apps: XRecMsMultiThreeTests.al
//   and XRecMsMultiAppsTests.al (corpus PR 1802).
// BC versions: 27, 28, 29

codeunit 76399 "LT XRE Two Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XRE Two Log";

    local procedure Start()
    var
        Row: Record "LT XRE Two";
    begin
        Row.DeleteAll();
        Log.Reset();
    end;

    local procedure SeedRow(EntryNo: Integer; Serial: Integer; Name: Text[30])
    var
        Row: Record "LT XRE Two";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := Serial;
        Row.Name := Name;
        Row.Insert(false);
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
    procedure Insert_AfterAssigns()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'B.OnBeforeInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'T.OnInsert r=1/42/A x=1/42/A eq=Yes rp=1/42/A');
        Observer.Expect('l4', 'A.OnInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'B.OnInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'A.OnAfterInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'B.OnAfterInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_AfterValidate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        Row.Init();
        Row."Entry No." := 1;
        Row.Validate(Serial, 42);
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'B.OnBeforeInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'T.OnInsert r=1/42/A x=1/42/A eq=Yes rp=1/42/A');
        Observer.Expect('l4', 'A.OnInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'B.OnInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'A.OnAfterInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'B.OnAfterInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_AfterClearValidate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        Clear(Row);
        Row."Entry No." := 1;
        Row.Validate(Serial, 42);
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeInsert r=1/42/ x=1/42/ eq=Yes lp=1/42/ rp=1/42/');
        Observer.Expect('l2', 'B.OnBeforeInsert r=1/42/ x=1/42/ eq=Yes lp=1/42/ rp=1/42/');
        Observer.Expect('l3', 'T.OnInsert r=1/42/ x=1/42/ eq=Yes rp=1/42/');
        Observer.Expect('l4', 'A.OnInsert r=1/42/ x=1/42/ eq=Yes lp=1/42/ rp=1/42/');
        Observer.Expect('l5', 'B.OnInsert r=1/42/ x=1/42/ eq=Yes lp=1/42/ rp=1/42/');
        Observer.Expect('l6', 'A.OnAfterInsert r=1/42/ x=1/42/ eq=Yes lp=1/42/ rp=1/42/');
        Observer.Expect('l7', 'B.OnAfterInsert r=1/42/ x=1/42/ eq=Yes lp=1/42/ rp=1/42/');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_AfterGetThenValidate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        SeedRow(9, 7, 'OLD');
        Row.Get(9);
        Row."Entry No." := 1;
        Row.Validate(Serial, 42);
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeInsert r=1/42/OLD x=1/42/OLD eq=Yes lp=1/42/OLD rp=1/42/OLD');
        Observer.Expect('l2', 'B.OnBeforeInsert r=1/42/OLD x=1/42/OLD eq=Yes lp=1/42/OLD rp=1/42/OLD');
        Observer.Expect('l3', 'T.OnInsert r=1/42/OLD x=1/42/OLD eq=Yes rp=1/42/OLD');
        Observer.Expect('l4', 'A.OnInsert r=1/42/OLD x=1/42/OLD eq=Yes lp=1/42/OLD rp=1/42/OLD');
        Observer.Expect('l5', 'B.OnInsert r=1/42/OLD x=1/42/OLD eq=Yes lp=1/42/OLD rp=1/42/OLD');
        Observer.Expect('l6', 'A.OnAfterInsert r=1/42/OLD x=1/42/OLD eq=Yes lp=1/42/OLD rp=1/42/OLD');
        Observer.Expect('l7', 'B.OnAfterInsert r=1/42/OLD x=1/42/OLD eq=Yes lp=1/42/OLD rp=1/42/OLD');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_AfterGetThenInit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        SeedRow(9, 7, 'OLD');
        Row.Get(9);
        Row.Init();
        Row."Entry No." := 1;
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeInsert r=1/0/ x=1/0/ eq=Yes lp=1/0/ rp=1/0/');
        Observer.Expect('l2', 'B.OnBeforeInsert r=1/0/ x=1/0/ eq=Yes lp=1/0/ rp=1/0/');
        Observer.Expect('l3', 'T.OnInsert r=1/0/ x=1/0/ eq=Yes rp=1/0/');
        Observer.Expect('l4', 'A.OnInsert r=1/0/ x=1/0/ eq=Yes lp=1/0/ rp=1/0/');
        Observer.Expect('l5', 'B.OnInsert r=1/0/ x=1/0/ eq=Yes lp=1/0/ rp=1/0/');
        Observer.Expect('l6', 'A.OnAfterInsert r=1/0/ x=1/0/ eq=Yes lp=1/0/ rp=1/0/');
        Observer.Expect('l7', 'B.OnAfterInsert r=1/0/ x=1/0/ eq=Yes lp=1/0/ rp=1/0/');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_False_NoTriggers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        Log.SetSubs(true);
        Row.Init();
        Row."Entry No." := 1;
        Row.Validate(Serial, 42);
        Row.Insert(false);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S.OnBeforeInsertEvent rt=No r=1/42/ rp=1/42/');
        Observer.Expect('l2', 'S.OnAfterInsertEvent rt=No r=1/42/ rp=1/42/');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ExtensionsWriteRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        Log.SetMode('extwrite');
        Row.Init();
        Row."Entry No." := 1;
        Row.Validate(Serial, 42);
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'B.OnBeforeInsert r=1/42/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'T.OnInsert r=1/88/EXTA x=1/42/A eq=No rp=1/42/A');
        Observer.Expect('l4', 'A.OnInsert r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'B.OnInsert r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'A.OnAfterInsert r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'B.OnAfterInsert r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_Temporary_AfterValidate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        TempRow.Init();
        TempRow."Entry No." := 1;
        TempRow.Validate(Serial, 42);
        TempRow.Name := 'T';
        TempRow.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeInsert r=1/42/T x=1/42/T eq=Yes lp=1/42/T rp=1/42/T');
        Observer.Expect('l2', 'B.OnBeforeInsert r=1/42/T x=1/42/T eq=Yes lp=1/42/T rp=1/42/T');
        Observer.Expect('l3', 'T.OnInsert r=1/42/T x=1/42/T eq=Yes rp=1/42/T');
        Observer.Expect('l4', 'A.OnInsert r=1/42/T x=1/42/T eq=Yes lp=1/42/T rp=1/42/T');
        Observer.Expect('l5', 'B.OnInsert r=1/42/T x=1/42/T eq=Yes lp=1/42/T rp=1/42/T');
        Observer.Expect('l6', 'A.OnAfterInsert r=1/42/T x=1/42/T eq=Yes lp=1/42/T rp=1/42/T');
        Observer.Expect('l7', 'B.OnAfterInsert r=1/42/T x=1/42/T eq=Yes lp=1/42/T rp=1/42/T');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_Temporary_ExtensionsWriteRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        Log.SetMode('extwrite');
        TempRow.Init();
        TempRow."Entry No." := 1;
        TempRow.Validate(Serial, 42);
        TempRow.Name := 'T';
        TempRow.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeInsert r=1/42/T x=1/42/T eq=Yes lp=1/42/T rp=1/42/T');
        Observer.Expect('l2', 'B.OnBeforeInsert r=1/42/EXTA x=1/42/T eq=No lp=1/42/T rp=1/42/T');
        Observer.Expect('l3', 'T.OnInsert r=1/88/EXTA x=1/42/T eq=No rp=1/42/T');
        Observer.Expect('l4', 'A.OnInsert r=1/88/EXTA x=1/42/T eq=No lp=1/42/T rp=1/42/T');
        Observer.Expect('l5', 'B.OnInsert r=1/88/EXTA x=1/42/T eq=No lp=1/42/T rp=1/42/T');
        Observer.Expect('l6', 'A.OnAfterInsert r=1/88/EXTA x=1/42/T eq=No lp=1/42/T rp=1/42/T');
        Observer.Expect('l7', 'B.OnAfterInsert r=1/88/EXTA x=1/42/T eq=No lp=1/42/T rp=1/42/T');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_CallerFilter_ExtensionsWriteRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        Log.SetMode('extwrite');
        Row.SetRange(Serial, 40, 50);
        Row.Init();
        Row."Entry No." := 1;
        Row.Validate(Serial, 42);
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeInsert r=1/42/ x=1/42/ eq=Yes lp=1/42/ rp=1/42/');
        Observer.Expect('l2', 'B.OnBeforeInsert r=1/42/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Expect('l3', 'T.OnInsert r=1/88/EXTA x=1/42/ eq=No rp=1/42/');
        Observer.Expect('l4', 'A.OnInsert r=1/88/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Expect('l5', 'B.OnInsert r=1/88/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Expect('l6', 'A.OnAfterInsert r=1/88/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Expect('l7', 'B.OnAfterInsert r=1/88/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_MarkedOnly_ExtensionsWriteRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        SeedRow(9, 7, 'OLD');
        Log.SetMode('extwrite');
        Row.Get(9);
        Row.Mark(true);
        Row.MarkedOnly(true);
        Row.Init();
        Row."Entry No." := 1;
        Row.Validate(Serial, 42);
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeInsert r=1/42/ x=1/42/ eq=Yes lp=1/42/ rp=1/42/');
        Observer.Expect('l2', 'B.OnBeforeInsert r=1/42/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Expect('l3', 'T.OnInsert r=1/88/EXTA x=1/42/ eq=No rp=1/42/');
        Observer.Expect('l4', 'A.OnInsert r=1/88/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Expect('l5', 'B.OnInsert r=1/88/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Expect('l6', 'A.OnAfterInsert r=1/88/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Expect('l7', 'B.OnAfterInsert r=1/88/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_ChangeCompany_ExtensionsWriteRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        Log.SetMode('extwrite');
        Row.ChangeCompany(CompanyName());
        Row.Init();
        Row."Entry No." := 1;
        Row.Validate(Serial, 42);
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeInsert r=1/42/ x=1/42/ eq=Yes lp=1/42/ rp=1/42/');
        Observer.Expect('l2', 'B.OnBeforeInsert r=1/42/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Expect('l3', 'T.OnInsert r=1/88/EXTA x=1/42/ eq=No rp=1/42/');
        Observer.Expect('l4', 'A.OnInsert r=1/88/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Expect('l5', 'B.OnInsert r=1/88/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Expect('l6', 'A.OnAfterInsert r=1/88/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Expect('l7', 'B.OnAfterInsert r=1/88/EXTA x=1/42/ eq=No lp=1/42/ rp=1/42/');
        Observer.Verify();
    end;

    [Test]
    procedure Insert_AfterModifySameVariable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        SeedRow(9, 7, 'OLD');
        Row.Get(9);
        Row.Validate(Serial, 8);
        Row.Modify(true);
        Row."Entry No." := 1;
        Row.Validate(Serial, 42);
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeInsert r=1/42/OLD x=1/42/OLD eq=Yes lp=1/42/OLD rp=1/42/OLD');
        Observer.Expect('l2', 'B.OnBeforeInsert r=1/42/OLD x=1/42/OLD eq=Yes lp=1/42/OLD rp=1/42/OLD');
        Observer.Expect('l3', 'T.OnInsert r=1/42/OLD x=1/42/OLD eq=Yes rp=1/42/OLD');
        Observer.Expect('l4', 'A.OnInsert r=1/42/OLD x=1/42/OLD eq=Yes lp=1/42/OLD rp=1/42/OLD');
        Observer.Expect('l5', 'B.OnInsert r=1/42/OLD x=1/42/OLD eq=Yes lp=1/42/OLD rp=1/42/OLD');
        Observer.Expect('l6', 'A.OnAfterInsert r=1/42/OLD x=1/42/OLD eq=Yes lp=1/42/OLD rp=1/42/OLD');
        Observer.Expect('l7', 'B.OnAfterInsert r=1/42/OLD x=1/42/OLD eq=Yes lp=1/42/OLD rp=1/42/OLD');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_AfterGet()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        SeedRow(1, 42, 'A');
        Row.Get(1);
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeDelete r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'B.OnBeforeDelete r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'T.OnDelete r=1/42/A x=1/42/A eq=Yes rp=1/42/A');
        Observer.Expect('l4', 'A.OnDelete r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'B.OnDelete r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'A.OnAfterDelete r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'B.OnAfterDelete r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_AfterGetAndAssign()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        SeedRow(1, 42, 'A');
        Row.Get(1);
        Row.Serial := 99;
        Row.Name := 'CHG';
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeDelete r=1/99/CHG x=1/99/CHG eq=Yes lp=1/99/CHG rp=1/99/CHG');
        Observer.Expect('l2', 'B.OnBeforeDelete r=1/99/CHG x=1/99/CHG eq=Yes lp=1/99/CHG rp=1/99/CHG');
        Observer.Expect('l3', 'T.OnDelete r=1/99/CHG x=1/99/CHG eq=Yes rp=1/99/CHG');
        Observer.Expect('l4', 'A.OnDelete r=1/99/CHG x=1/99/CHG eq=Yes lp=1/99/CHG rp=1/99/CHG');
        Observer.Expect('l5', 'B.OnDelete r=1/99/CHG x=1/99/CHG eq=Yes lp=1/99/CHG rp=1/99/CHG');
        Observer.Expect('l6', 'A.OnAfterDelete r=1/99/CHG x=1/99/CHG eq=Yes lp=1/99/CHG rp=1/99/CHG');
        Observer.Expect('l7', 'B.OnAfterDelete r=1/99/CHG x=1/99/CHG eq=Yes lp=1/99/CHG rp=1/99/CHG');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_AfterGetAndValidate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        SeedRow(1, 42, 'A');
        Row.Get(1);
        Row.Validate(Serial, 99);
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeDelete r=1/99/A x=1/99/A eq=Yes lp=1/99/A rp=1/99/A');
        Observer.Expect('l2', 'B.OnBeforeDelete r=1/99/A x=1/99/A eq=Yes lp=1/99/A rp=1/99/A');
        Observer.Expect('l3', 'T.OnDelete r=1/99/A x=1/99/A eq=Yes rp=1/99/A');
        Observer.Expect('l4', 'A.OnDelete r=1/99/A x=1/99/A eq=Yes lp=1/99/A rp=1/99/A');
        Observer.Expect('l5', 'B.OnDelete r=1/99/A x=1/99/A eq=Yes lp=1/99/A rp=1/99/A');
        Observer.Expect('l6', 'A.OnAfterDelete r=1/99/A x=1/99/A eq=Yes lp=1/99/A rp=1/99/A');
        Observer.Expect('l7', 'B.OnAfterDelete r=1/99/A x=1/99/A eq=Yes lp=1/99/A rp=1/99/A');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_AfterModifySameVariable()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        SeedRow(1, 42, 'A');
        Row.Get(1);
        Row.Validate(Serial, 43);
        Row.Modify(true);
        Row.Name := 'CHG';
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeDelete r=1/43/CHG x=1/43/CHG eq=Yes lp=1/43/CHG rp=1/43/CHG');
        Observer.Expect('l2', 'B.OnBeforeDelete r=1/43/CHG x=1/43/CHG eq=Yes lp=1/43/CHG rp=1/43/CHG');
        Observer.Expect('l3', 'T.OnDelete r=1/43/CHG x=1/43/CHG eq=Yes rp=1/43/CHG');
        Observer.Expect('l4', 'A.OnDelete r=1/43/CHG x=1/43/CHG eq=Yes lp=1/43/CHG rp=1/43/CHG');
        Observer.Expect('l5', 'B.OnDelete r=1/43/CHG x=1/43/CHG eq=Yes lp=1/43/CHG rp=1/43/CHG');
        Observer.Expect('l6', 'A.OnAfterDelete r=1/43/CHG x=1/43/CHG eq=Yes lp=1/43/CHG rp=1/43/CHG');
        Observer.Expect('l7', 'B.OnAfterDelete r=1/43/CHG x=1/43/CHG eq=Yes lp=1/43/CHG rp=1/43/CHG');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_False_NoTriggers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        SeedRow(1, 42, 'A');
        Log.SetSubs(true);
        Row.Get(1);
        Row.Delete(false);
        ObserveLog(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S.OnBeforeDeleteEvent rt=No r=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'S.OnAfterDeleteEvent rt=No r=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ExtensionsWriteRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        SeedRow(1, 42, 'A');
        Log.SetMode('extwrite');
        Row.Get(1);
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeDelete r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'B.OnBeforeDelete r=1/42/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'T.OnDelete r=1/88/EXTA x=1/42/A eq=No rp=1/42/A');
        Observer.Expect('l4', 'A.OnDelete r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'B.OnDelete r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'A.OnAfterDelete r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'B.OnAfterDelete r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_Temporary_ExtensionsWriteRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        TempRow."Entry No." := 1;
        TempRow.Serial := 42;
        TempRow.Name := 'T';
        TempRow.Insert(false);
        Log.SetMode('extwrite');
        TempRow.Get(1);
        TempRow.Serial := 99;
        TempRow.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeDelete r=1/99/T x=1/99/T eq=Yes lp=1/99/T rp=1/99/T');
        Observer.Expect('l2', 'B.OnBeforeDelete r=1/99/EXTA x=1/99/T eq=No lp=1/99/T rp=1/99/T');
        Observer.Expect('l3', 'T.OnDelete r=1/88/EXTA x=1/99/T eq=No rp=1/99/T');
        Observer.Expect('l4', 'A.OnDelete r=1/88/EXTA x=1/99/T eq=No lp=1/99/T rp=1/99/T');
        Observer.Expect('l5', 'B.OnDelete r=1/88/EXTA x=1/99/T eq=No lp=1/99/T rp=1/99/T');
        Observer.Expect('l6', 'A.OnAfterDelete r=1/88/EXTA x=1/99/T eq=No lp=1/99/T rp=1/99/T');
        Observer.Expect('l7', 'B.OnAfterDelete r=1/88/EXTA x=1/99/T eq=No lp=1/99/T rp=1/99/T');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_CallerFilter_ExtensionsWriteRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        SeedRow(1, 42, 'A');
        SeedRow(2, 55, 'B');
        Log.SetMode('extwrite');
        Row.SetRange(Serial, 40, 50);
        Row.FindFirst();
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeDelete r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'B.OnBeforeDelete r=1/42/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'T.OnDelete r=1/88/EXTA x=1/42/A eq=No rp=1/42/A');
        Observer.Expect('l4', 'A.OnDelete r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'B.OnDelete r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'A.OnAfterDelete r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'B.OnAfterDelete r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_ChangeCompany_ExtensionsWriteRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        SeedRow(1, 42, 'A');
        Log.SetMode('extwrite');
        Row.ChangeCompany(CompanyName());
        Row.Get(1);
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'A.OnBeforeDelete r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'B.OnBeforeDelete r=1/42/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'T.OnDelete r=1/88/EXTA x=1/42/A eq=No rp=1/42/A');
        Observer.Expect('l4', 'A.OnDelete r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'B.OnDelete r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'A.OnAfterDelete r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'B.OnAfterDelete r=1/88/EXTA x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Subscribers_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        Log.SetSubs(true);
        Row.Init();
        Row."Entry No." := 1;
        Row.Validate(Serial, 42);
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.OnBeforeInsertEvent rt=Yes r=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'A.OnBeforeInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'B.OnBeforeInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'T.OnInsert r=1/42/A x=1/42/A eq=Yes rp=1/42/A');
        Observer.Expect('l5', 'A.OnInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'B.OnInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'A.OnAfterInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'B.OnAfterInsert r=1/42/A x=1/42/A eq=Yes lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'S.OnAfterInsertEvent rt=Yes r=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Subscribers_Insert_SubscriberWritesName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        Log.SetSubs(true);
        Log.SetMode('subwrite');
        Row.Init();
        Row."Entry No." := 1;
        Row.Validate(Serial, 42);
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.OnBeforeInsertEvent rt=Yes r=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'A.OnBeforeInsert r=1/42/SUBW x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'B.OnBeforeInsert r=1/42/SUBW x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'T.OnInsert r=1/42/SUBW x=1/42/A eq=No rp=1/42/A');
        Observer.Expect('l5', 'A.OnInsert r=1/42/SUBW x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'B.OnInsert r=1/42/SUBW x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'A.OnAfterInsert r=1/42/SUBW x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'B.OnAfterInsert r=1/42/SUBW x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'S.OnAfterInsertEvent rt=Yes r=1/42/SUBW rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Subscribers_Insert_Temporary()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        Log.SetSubs(true);
        TempRow.Init();
        TempRow."Entry No." := 1;
        TempRow.Validate(Serial, 42);
        TempRow.Name := 'T';
        TempRow.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.OnBeforeInsertEvent rt=Yes r=1/42/T rp=1/42/T');
        Observer.Expect('l2', 'A.OnBeforeInsert r=1/42/T x=1/42/T eq=Yes lp=1/42/T rp=1/42/T');
        Observer.Expect('l3', 'B.OnBeforeInsert r=1/42/T x=1/42/T eq=Yes lp=1/42/T rp=1/42/T');
        Observer.Expect('l4', 'T.OnInsert r=1/42/T x=1/42/T eq=Yes rp=1/42/T');
        Observer.Expect('l5', 'A.OnInsert r=1/42/T x=1/42/T eq=Yes lp=1/42/T rp=1/42/T');
        Observer.Expect('l6', 'B.OnInsert r=1/42/T x=1/42/T eq=Yes lp=1/42/T rp=1/42/T');
        Observer.Expect('l7', 'A.OnAfterInsert r=1/42/T x=1/42/T eq=Yes lp=1/42/T rp=1/42/T');
        Observer.Expect('l8', 'B.OnAfterInsert r=1/42/T x=1/42/T eq=Yes lp=1/42/T rp=1/42/T');
        Observer.Expect('l9', 'S.OnAfterInsertEvent rt=Yes r=1/42/T rp=1/42/T');
        Observer.Verify();
    end;

    [Test]
    procedure Subscribers_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        SeedRow(1, 42, 'A');
        Log.SetSubs(true);
        Row.Get(1);
        Row.Serial := 99;
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.OnBeforeDeleteEvent rt=Yes r=1/99/A rp=1/99/A');
        Observer.Expect('l2', 'A.OnBeforeDelete r=1/99/A x=1/99/A eq=Yes lp=1/99/A rp=1/99/A');
        Observer.Expect('l3', 'B.OnBeforeDelete r=1/99/A x=1/99/A eq=Yes lp=1/99/A rp=1/99/A');
        Observer.Expect('l4', 'T.OnDelete r=1/99/A x=1/99/A eq=Yes rp=1/99/A');
        Observer.Expect('l5', 'A.OnDelete r=1/99/A x=1/99/A eq=Yes lp=1/99/A rp=1/99/A');
        Observer.Expect('l6', 'B.OnDelete r=1/99/A x=1/99/A eq=Yes lp=1/99/A rp=1/99/A');
        Observer.Expect('l7', 'A.OnAfterDelete r=1/99/A x=1/99/A eq=Yes lp=1/99/A rp=1/99/A');
        Observer.Expect('l8', 'B.OnAfterDelete r=1/99/A x=1/99/A eq=Yes lp=1/99/A rp=1/99/A');
        Observer.Expect('l9', 'S.OnAfterDeleteEvent rt=Yes r=1/99/A rp=1/99/A');
        Observer.Verify();
    end;

    [Test]
    procedure Subscribers_Delete_SubscriberWritesName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRE Two";
        TempRow: Record "LT XRE Two" temporary;
    begin
        Start();
        SeedRow(1, 42, 'A');
        Log.SetSubs(true);
        Log.SetMode('subwrite');
        Row.Get(1);
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'S.OnBeforeDeleteEvent rt=Yes r=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'A.OnBeforeDelete r=1/42/SUBW x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'B.OnBeforeDelete r=1/42/SUBW x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'T.OnDelete r=1/42/SUBW x=1/42/A eq=No rp=1/42/A');
        Observer.Expect('l5', 'A.OnDelete r=1/42/SUBW x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'B.OnDelete r=1/42/SUBW x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'A.OnAfterDelete r=1/42/SUBW x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'B.OnAfterDelete r=1/42/SUBW x=1/42/A eq=No lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'S.OnAfterDeleteEvent rt=Yes r=1/42/SUBW rp=1/42/A');
        Observer.Verify();
    end;
}
