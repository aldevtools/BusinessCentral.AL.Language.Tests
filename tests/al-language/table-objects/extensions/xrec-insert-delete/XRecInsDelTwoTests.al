// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecInsDelObjects.al (76385, 76386, 76389, 76392, 76393)
// Probe (al-runner issues 9180 and 9206): what xRec holds when two table extensions of one table both declare the insert and delete
//   triggers: in each extension's OnBeforeInsert, OnInsert, OnAfterInsert, OnBeforeDelete, OnDelete and OnAfterDelete, in a local
//   procedure of the extension, through the table procedure ReadXRec, and in the table's own OnInsert and OnDelete after the
//   OnBefore trigger of the extensions (and of OnBefore event subscribers) changed Rec. Each shape on a normal and a temporary
//   record, with Insert(true) and Insert(false), Delete(true) and Delete(false), after Init, Get, an assignment and Validate.
// Facts: OBSERVE (filled in by the observe run)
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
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
        Observer.Finish();
    end;
}
