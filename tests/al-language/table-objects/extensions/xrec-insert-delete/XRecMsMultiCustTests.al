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
// Facts (BC 27.5, 28.5 and 29.0 gave the same values): order on Insert(true): OnBeforeInsertEvent subscriber, the extension's
//   OnBeforeInsert, Customer's own OnInsert (its OnAfterOnInsert event), the extension's OnInsert, OnAfterInsert, OnAfterInsertEvent.
//   xRec everywhere is the copy of Rec taken before the first trigger: Customer's OnInsert sets "Invoice Disc. Code" on Rec, and the
//   extension's OnInsert and OnAfterInsert still see the old value in xRec. xRec.SystemId is null on a fresh insert and keeps the
//   SystemId of the row the variable last read (after Get of another row). Delete(true) after Get and a field change: xRec holds the
//   changed field. Writes to Rec and to xRec in the extension behave as on an own table.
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
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=Yes rp=XRM1/A/');
        Observer.Expect('l2', 'E.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l3', 'T.AfterOnInsert r=XRM1/A/XRM1 x=XRM1/A/ xs0=Yes');
        Observer.Expect('l4', 'E.I r=XRM1/A/XRM1 x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l5', 'E.AI r=XRM1/A/XRM1 x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l6', 'S.AI r=XRM1/A/XRM1 rt=Yes rp=XRM1/A/');
        Observer.Expect('caller', 'XRM1/A/XRM1');
        Observer.Verify();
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
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l2', 'S.AI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('stored', 'XRM1/A/;');
        Observer.Verify();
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
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l2', 'S.AI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('stored', 'XRM1/A/;');
        Observer.Verify();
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
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'S.BI r=XRM9/OLD/ rt=No rp=XRM9/OLD/');
        Observer.Expect('l2', 'S.AI r=XRM9/OLD/ rt=No rp=XRM9/OLD/');
        Observer.Expect('l3', 'S.BI r=XRM1/A/ rt=Yes rp=XRM1/A/');
        Observer.Expect('l4', 'E.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l5', 'T.AfterOnInsert r=XRM1/A/XRM1 x=XRM1/A/ xs0=No');
        Observer.Expect('l6', 'E.I r=XRM1/A/XRM1 x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l7', 'E.AI r=XRM1/A/XRM1 x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l8', 'S.AI r=XRM1/A/XRM1 rt=Yes rp=XRM1/A/');
        Observer.Verify();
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
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l2', 'S.AI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l3', 'S.BD r=XRM1/CHG/ rt=Yes rp=XRM1/CHG/');
        Observer.Expect('l4', 'E.BD r=XRM1/CHG/ x=XRM1/CHG/ lp=XRM1/CHG/ rp=XRM1/CHG/');
        Observer.Expect('l5', 'E.D r=XRM1/CHG/ x=XRM1/CHG/ lp=XRM1/CHG/ rp=XRM1/CHG/');
        Observer.Expect('l6', 'E.AD r=XRM1/CHG/ x=XRM1/CHG/ lp=XRM1/CHG/ rp=XRM1/CHG/');
        Observer.Expect('l7', 'S.AD r=XRM1/CHG/ rt=Yes rp=XRM1/CHG/');
        Observer.Expect('stored', '');
        Observer.Verify();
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
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l2', 'S.AI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l3', 'S.BD r=XRM1// rt=Yes rp=XRM1//');
        Observer.Expect('l4', 'E.BD r=XRM1// x=XRM1// lp=XRM1// rp=XRM1//');
        Observer.Expect('l5', 'E.D r=XRM1// x=XRM1// lp=XRM1// rp=XRM1//');
        Observer.Expect('l6', 'E.AD r=XRM1// x=XRM1// lp=XRM1// rp=XRM1//');
        Observer.Expect('l7', 'S.AD r=XRM1// rt=Yes rp=XRM1//');
        Observer.Expect('stored', '');
        Observer.Verify();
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
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l2', 'S.AI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l3', 'S.BD r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l4', 'S.AD r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('stored', '');
        Observer.Verify();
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
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l2', 'S.AI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l3', 'S.BD r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l4', 'S.AD r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('stored', '');
        Observer.Verify();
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
        Observer.Expect('lines', '14');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l2', 'S.AI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l3', 'S.BI r=XRM2/B/ rt=No rp=XRM2/B/');
        Observer.Expect('l4', 'S.AI r=XRM2/B/ rt=No rp=XRM2/B/');
        Observer.Expect('l5', 'S.BD r=XRM1/A/ rt=Yes rp=XRM1/A/');
        Observer.Expect('l6', 'E.BD r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l7', 'E.D r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l8', 'E.AD r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l9', 'S.AD r=XRM1/A/ rt=Yes rp=XRM1/A/');
        Observer.Expect('l10', 'S.BD r=XRM2/B/ rt=Yes rp=XRM2/B/');
        Observer.Expect('l11', 'E.BD r=XRM2/B/ x=XRM2/B/ lp=XRM2/B/ rp=XRM2/B/');
        Observer.Expect('l12', 'E.D r=XRM2/B/ x=XRM2/B/ lp=XRM2/B/ rp=XRM2/B/');
        Observer.Expect('l13', 'E.AD r=XRM2/B/ x=XRM2/B/ lp=XRM2/B/ rp=XRM2/B/');
        Observer.Expect('l14', 'S.AD r=XRM2/B/ rt=Yes rp=XRM2/B/');
        Observer.Expect('stored', '');
        Observer.Verify();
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
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=Yes rp=XRM1/A/');
        Observer.Expect('l2', 'E.BI r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l3', 'T.AfterOnInsert r=XRM1/EXTW/XRM1 x=XRM1/A/ xs0=Yes');
        Observer.Expect('l4', 'E.I r=XRM1/EXTW/XRM1 x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l5', 'E.AI r=XRM1/EXTW/XRM1 x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l6', 'S.AI r=XRM1/EXTW/XRM1 rt=Yes rp=XRM1/A/');
        Observer.Expect('caller', 'XRM1/EXTW/XRM1');
        Observer.Verify();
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
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l2', 'S.AI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l3', 'S.BD r=XRM1/A/ rt=Yes rp=XRM1/A/');
        Observer.Expect('l4', 'E.BD r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l5', 'E.D r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l6', 'E.AD r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/');
        Observer.Expect('l7', 'S.AD r=XRM1/EXTW/ rt=Yes rp=XRM1/A/');
        Observer.Verify();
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
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=Yes rp=XRM1/A/');
        Observer.Expect('l2', 'E.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l3', 'T.AfterOnInsert r=XRM1/A/XRM1 x=XRM1/A/ xs0=No');
        Observer.Expect('l4', 'E.I r=XRM1/A/XRM1 x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l5', 'E.AI r=XRM1/A/XRM1 x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l6', 'S.AI r=XRM1/A/XRM1 rt=Yes rp=XRM1/A/');
        Observer.Verify();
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
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=Yes rp=XRM1/A/');
        Observer.Expect('l2', 'E.BI r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/ rp=XRM1/XW/');
        Observer.Expect('l3', 'T.AfterOnInsert r=XRM1/A/XRM1 x=XRM1/XW/ xs0=Yes');
        Observer.Expect('l4', 'E.I r=XRM1/A/XRM1 x=XRM1/XW/ lp=XRM1/XW/ rp=XRM1/XW/');
        Observer.Expect('l5', 'E.AI r=XRM1/A/XRM1 x=XRM1/XW/ lp=XRM1/XW/ rp=XRM1/XW/');
        Observer.Expect('l6', 'S.AI r=XRM1/A/XRM1 rt=Yes rp=XRM1/XW/');
        Observer.Verify();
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
        Observer.Expect('lines', '7');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l2', 'S.AI r=XRM1/A/ rt=No rp=XRM1/A/');
        Observer.Expect('l3', 'S.BD r=XRM1/A/ rt=Yes rp=XRM1/A/');
        Observer.Expect('l4', 'E.BD r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/ rp=XRM1/XW/');
        Observer.Expect('l5', 'E.D r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/ rp=XRM1/XW/');
        Observer.Expect('l6', 'E.AD r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/ rp=XRM1/XW/');
        Observer.Expect('l7', 'S.AD r=XRM1/A/ rt=Yes rp=XRM1/XW/');
        Observer.Verify();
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
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S.BI r=XRM1/A/ rt=Yes rp=XRM1/A/');
        Observer.Expect('l2', 'E.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/ xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l3', 'T.AfterOnInsert r=XRM1/A/XRM1 x=XRM1/A/ xs0=Yes');
        Observer.Expect('l4', 'E.I r=XRM1/A/XRM1 x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/ xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l5', 'E.AI r=XRM1/A/XRM1 x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/ xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l6', 'S.AI r=XRM1/A/XRM1 rt=Yes rp=XRM1/A/');
        Observer.Verify();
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
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'E.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/ xf=[No.: XRM1..XRM9] rf=[No.: XRM1..XRM9] xk=No. rk=No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l2', 'E.I r=XRM1/A/XRM1 x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/ xf=[No.: XRM1..XRM9] rf=[No.: XRM1..XRM9] xk=No. rk=No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l3', 'E.AI r=XRM1/A/XRM1 x=XRM1/A/ lp=XRM1/A/ rp=XRM1/A/ xf=[No.: XRM1..XRM9] rf=[No.: XRM1..XRM9] xk=No. rk=No. xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Verify();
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
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S.BI r=XRM1/R/ rt=Yes rp=XRM1/R/');
        Observer.Expect('l2', 'E.BI r=XRM1/R/ x=XRM1/R/ lp=XRM1/R/ rp=XRM1/R/');
        Observer.Expect('l3', 'T.AfterOnInsert r=XRM1/R/XRM1 x=XRM1/R/ xs0=Yes');
        Observer.Expect('l4', 'E.I r=XRM1/R/XRM1 x=XRM1/R/ lp=XRM1/R/ rp=XRM1/R/');
        Observer.Expect('l5', 'E.AI r=XRM1/R/XRM1 x=XRM1/R/ lp=XRM1/R/ rp=XRM1/R/');
        Observer.Expect('l6', 'S.AI r=XRM1/R/XRM1 rt=Yes rp=XRM1/R/');
        Observer.Verify();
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
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'S.BI r=XRM5//XRM5 rt=Yes rp=//');
        Observer.Expect('l2', 'E.BI r=XRM5//XRM5 x=// lp=// rp=//');
        Observer.Expect('l3', 'T.AfterOnInsert r=XRM5//XRM5 x=// xs0=Yes');
        Observer.Expect('l4', 'E.I r=XRM5//XRM5 x=// lp=// rp=//');
        Observer.Expect('l5', 'E.AI r=XRM5//XRM5 x=// lp=// rp=//');
        Observer.Expect('l6', 'S.AI r=XRM5//XRM5 rt=Yes rp=//');
        Observer.Expect('stored', 'XRM5/P/XRM5;');
        Observer.Verify();
    end;
}
