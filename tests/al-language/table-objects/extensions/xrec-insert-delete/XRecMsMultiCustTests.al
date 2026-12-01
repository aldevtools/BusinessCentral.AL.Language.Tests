// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecMsMultiCustObjects.al (78140-78143); Base Application table Customer
//   (rows XRM1 to XRM5 only, written inside the tests)
// Probe (al-runner issues 6924, 9180, 9206): what xRec holds in the insert and delete triggers of a table extension of a Microsoft
//   table (Base Application's Customer), in a local procedure of the extension (lp), in a procedure of the extension the triggers
//   call on Rec (rp), in OnBefore/OnAfter InsertEvent and DeleteEvent subscribers, and in Customer's own OnInsert (its
//   OnAfterOnInsert(var Customer; xCustomer) event hands the table trigger's xRec to a subscriber). Calls: Insert(true), Insert(),
//   Insert(false), Delete(true), Delete(), Delete(false), DeleteAll(true) with SetRange; the extension's OnBefore trigger that writes
//   Rec, assigns xRec := Rec or writes a field of xRec; a caller filter; RecordRef.Insert(true); TestPage.OpenNew.
// Not measured: xRec in Customer's own OnDelete (no event of Customer hands the delete trigger's xRec out, and Microsoft's code
//   cannot be changed); Insert and Delete of a normal (not temporary) record inside a TryFunction (the test session runs with
//   DisableWriteInsideTryFunctions, so the write is an error before any trigger runs); Modify and Rename (other probes).
// BC versions: 27, 28, 29

codeunit 78144 "LT XRM Cust Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XRM Cust Log";

    local procedure Start()
    var
        Cust: Record Customer;
    begin
        Cust.SetFilter("No.", 'XRM*');
        Cust.DeleteAll(false);
        Log.Reset();
        Log.SetSubs(true);
    end;

    local procedure SeedCust(No: Code[20]; Name: Text[100])
    var
        Cust: Record Customer;
    begin
        Cust.Init();
        Cust."No." := No;
        Cust.Name := Name;
        Cust.Insert(false);
    end;

    local procedure NewCust(var Cust: Record Customer; No: Code[20]; Name: Text[100])
    begin
        Cust.Init();
        Cust."No." := No;
        Cust.Name := Name;
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    local procedure ObserveStored(var Observer: Codeunit "Probe Observer")
    var
        Cust: Record Customer;
        Rows: Text;
    begin
        Cust.SetFilter("No.", 'XRM*');
        if Cust.FindSet() then
            repeat
                Rows += Log.Fmt(Cust."No.", Cust.Name, Cust."Invoice Disc. Code") + ';';
            until Cust.Next() = 0;
        Observer.Observe('stored', Rows);
    end;

    [Test]
    procedure Insert_True_Customer()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        NewCust(Cust, 'XRM1', 'A');
        Cust.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('caller', Log.Fmt(Cust."No.", Cust.Name, Cust."Invoice Disc. Code"));
        Observer.Finish();
    end;

    [Test]
    procedure Insert_NoArg_Customer()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        NewCust(Cust, 'XRM1', 'A');
        Cust.Insert();
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Insert_False_Customer()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        NewCust(Cust, 'XRM1', 'A');
        Cust.Insert(false);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Insert_True_Customer_AfterGetOtherRow()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        SeedCust('XRM9', 'OLD');
        Cust.Get('XRM9');
        Cust."No." := 'XRM1';
        Cust.Name := 'A';
        Cust.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Delete_True_Customer_AfterGetAssign()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        SeedCust('XRM1', 'A');
        Cust.Get('XRM1');
        Cust.Name := 'CHG';
        Cust.Delete(true);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Delete_True_Customer_KeyOnly()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        SeedCust('XRM1', 'A');
        Cust."No." := 'XRM1';
        Cust.Delete(true);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Delete_NoArg_Customer()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        SeedCust('XRM1', 'A');
        Cust.Get('XRM1');
        Cust.Delete();
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Delete_False_Customer()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        SeedCust('XRM1', 'A');
        Cust.Get('XRM1');
        Cust.Delete(false);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure DeleteAll_True_Customer_SetRange()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        SeedCust('XRM1', 'A');
        SeedCust('XRM2', 'B');
        Cust.SetRange("No.", 'XRM1', 'XRM2');
        Cust.DeleteAll(true);
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Insert_True_Customer_ExtWritesName()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        Log.SetMode('extwrite');
        NewCust(Cust, 'XRM1', 'A');
        Cust.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('caller', Log.Fmt(Cust."No.", Cust.Name, Cust."Invoice Disc. Code"));
        Observer.Finish();
    end;

    [Test]
    procedure Delete_True_Customer_ExtWritesName()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        SeedCust('XRM1', 'A');
        Log.SetMode('extwrite');
        Cust.Get('XRM1');
        Cust.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Insert_True_Customer_ExtAssignsXRecFromRec()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        Log.SetMode('assign');
        NewCust(Cust, 'XRM1', 'A');
        Cust.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Insert_True_Customer_ExtWritesXRecField()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        Log.SetMode('xwrite');
        NewCust(Cust, 'XRM1', 'A');
        Cust.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Delete_True_Customer_ExtWritesXRecField()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        SeedCust('XRM1', 'A');
        Log.SetMode('xwrite');
        Cust.Get('XRM1');
        Cust.Delete(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Insert_True_Customer_SystemId()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        Log.SetMode('sid');
        NewCust(Cust, 'XRM1', 'A');
        Cust.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Insert_True_Customer_CallerFilter_Filters()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
    begin
        Start();
        Log.SetSubs(false);
        Log.SetMode('filters');
        Cust.SetRange("No.", 'XRM1', 'XRM9');
        NewCust(Cust, 'XRM1', 'A');
        Cust.Insert(true);
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Insert_True_Customer_CallerFilter_Filters_More1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.More();
    end;

    [Test]
    procedure Insert_True_Customer_RecordRefOpen()
    var
        Observer: Codeunit "Probe Observer";
        Cust: Record Customer;
        RecRef: RecordRef;
    begin
        Start();
        RecRef.Open(Database::Customer);
        RecRef.Init();
        RecRef.Field(Cust.FieldNo("No.")).Value := 'XRM1';
        RecRef.Field(Cust.FieldNo(Name)).Value := 'R';
        RecRef.Insert(true);
        RecRef.Close();
        ObserveLog(Observer);
        Observer.Finish();
    end;

    [Test]
    procedure Insert_Customer_TestPageOpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT XRM Cust Card";
    begin
        Start();
        Card.OpenNew();
        Card."No.".SetValue('XRM5');
        Card.Name.SetValue('P');
        Card.Close();
        ObserveLog(Observer);
        ObserveStored(Observer);
        Observer.Finish();
    end;
}
