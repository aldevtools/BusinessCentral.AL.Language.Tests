// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); "XA XRW Ms Log" (78242) of XApp A; extensions of Base Application tables in XApp B
//   (78257, 78258, 78259), XApp C (78262) and XApp D (78266); Base Application tables Customer, Payment Terms and Payment
//   Method (rows XRW1 and XRW2 only, written inside the tests)
// Probe (al-runner issue 6924): what xRec holds in the insert and delete triggers of table extensions of Microsoft tables
//   when the extensions are in dependency apps and declare only some triggers: Customer with three extensions (XApp B: only
//   OnAfterInsert; XApp C: only OnBeforeDelete, writes "Name 2"; XApp D: OnBeforeInsert, writes "Name 2", and OnAfterDelete;
//   in the corpus also the main app's six-trigger extension of XRecMsMultiCustObjects.al); Payment Terms with one extension
//   (XApp B: only OnAfterInsert); Payment Method with one extension (XApp B: only OnBeforeDelete, writes Description).
//   Calls: Insert(true) and Insert(false) after Init, the key, Validate of Name/Description, SetRange of the key (Customer:
//   SetCurrentKey("Search Name")); Delete(true) and Delete(false) after Get and Validate; DeleteAll(true) of two rows with SetFilter.
// Facts (BC 27.5, 28.5 and 29.0 gave the same values): xRec in every declared extension trigger is a copy of Rec as the
//   caller passed it (Validate included), with the caller's filters and key. What the table's own OnInsert sets on Rec is seen
//   in Rec, not in xRec: Customer's "Invoice Disc. Code" (set to "No.") and Payment Terms' "Last Modified Date Time" are empty
//   in xRec in OnAfterInsert. An OnBefore trigger's write to Rec is seen in Rec by the later triggers, never in xRec.
//   Order on Customer: Insert: D OnBeforeInsert, B OnAfterInsert; Delete: C OnBeforeDelete, D OnAfterDelete. A table with no
//   declared delete (or insert) trigger in any extension logs nothing for that call. Insert(false) and Delete(false) run no
//   extension trigger.
// Not measured: xRec in a Microsoft table's own OnInsert/OnDelete (Microsoft's code cannot be changed); subscribers of
//   Microsoft tables (XRecMsMultiCustTests.al); Modify and Rename.
// BC versions: 27, 28, 29

codeunit 78291 "LT XRW Ms Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XRW Ms Log";

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    local procedure StartCust()
    var
        Row: Record "Customer";
    begin
        Row.SetFilter("No.", 'XRW*');
        Row.DeleteAll(false);
    end;

    local procedure SeedCust(NewKey: Code[20]; NewText: Text[100])
    var
        Row: Record "Customer";
    begin
        Row.Init();
        Row."No." := NewKey;
        Row.Name := NewText;
        Row.Insert(false);
    end;

    local procedure StartPT()
    var
        Row: Record "Payment Terms";
    begin
        Row.SetFilter(Code, 'XRW*');
        Row.DeleteAll(false);
    end;

    local procedure SeedPT(NewKey: Code[10]; NewText: Text[100])
    var
        Row: Record "Payment Terms";
    begin
        Row.Init();
        Row.Code := NewKey;
        Row.Description := NewText;
        Row.Insert(false);
    end;

    local procedure StartPM()
    var
        Row: Record "Payment Method";
    begin
        Row.SetFilter(Code, 'XRW*');
        Row.DeleteAll(false);
    end;

    local procedure SeedPM(NewKey: Code[10]; NewText: Text[100])
    var
        Row: Record "Payment Method";
    begin
        Row.Init();
        Row.Code := NewKey;
        Row.Description := NewText;
        Row.Insert(false);
    end;

    [Test]
    procedure Cust_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Customer";
        Stored: Record "Customer";
    begin
        Log.Reset();
        StartCust();
        Row.Init();
        Row."No." := 'XRW1';
        Row.Validate(Name, 'NEW');
        Row.SetRange("No.", 'XRW1');
        Row.SetCurrentKey("Search Name");
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get('XRW1') then
            Observer.Observe('stored', Stored.Name + '/' + Stored."Name 2" + '/' + Stored."Invoice Disc. Code")
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'D.BI r=XRW1/NEW/ rd= x=XRW1/NEW/ xd= xf=[No.: XRW1] xk=Search Name xc=0');
        Observer.Expect('l2', 'B.AI r=XRW1/NEW/D rd=XRW1 x=XRW1/NEW/ xd= xf=[No.: XRW1] xk=Search Name xc=1');
        Observer.Expect('stored', 'NEW/D/XRW1');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Customer";
        Stored: Record "Customer";
    begin
        Log.Reset();
        StartCust();
        Row.Init();
        Row."No." := 'XRW1';
        Row.Validate(Name, 'NEW');
        Row.SetRange("No.", 'XRW1');
        Row.SetCurrentKey("Search Name");
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get('XRW1') then
            Observer.Observe('stored', Stored.Name + '/' + Stored."Name 2" + '/' + Stored."Invoice Disc. Code")
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', 'NEW//');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Customer";
        Stored: Record "Customer";
    begin
        Log.Reset();
        StartCust();
        SeedCust('XRW1', 'OLD');
        Row.Get('XRW1');
        Row.Validate(Name, 'NEW');
        Row.SetRange("No.", 'XRW1');
        Row.SetCurrentKey("Search Name");
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Stored.SetFilter("No.", 'XRW*');
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'C.BD r=XRW1/NEW/ rd= x=XRW1/NEW/ xd= xf=[No.: XRW1] xk=Search Name xc=1');
        Observer.Expect('l2', 'D.AD r=XRW1/NEW/C rd= x=XRW1/NEW/ xd= xf=[No.: XRW1] xk=Search Name xc=0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Customer";
        Stored: Record "Customer";
    begin
        Log.Reset();
        StartCust();
        SeedCust('XRW1', 'OLD');
        Row.Get('XRW1');
        Row.Validate(Name, 'NEW');
        Row.SetRange("No.", 'XRW1');
        Row.SetCurrentKey("Search Name");
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Stored.SetFilter("No.", 'XRW*');
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Expect('lines', '0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Cust_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Customer";
        Stored: Record "Customer";
    begin
        Log.Reset();
        StartCust();
        SeedCust('XRW1', 'A');
        SeedCust('XRW2', 'B');
        Row.SetFilter("No.", 'XRW1|XRW2');
        Row.SetCurrentKey("Search Name");
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Stored.SetFilter("No.", 'XRW*');
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'C.BD r=XRW1/A/ rd= x=XRW1/A/ xd= xf=[No.: XRW1|XRW2] xk=Search Name xc=2');
        Observer.Expect('l2', 'D.AD r=XRW1/A/C rd= x=XRW1/A/ xd= xf=[No.: XRW1|XRW2] xk=Search Name xc=1');
        Observer.Expect('l3', 'C.BD r=XRW2/B/ rd= x=XRW2/B/ xd= xf=[No.: XRW1|XRW2] xk=Search Name xc=1');
        Observer.Expect('l4', 'D.AD r=XRW2/B/C rd= x=XRW2/B/ xd= xf=[No.: XRW1|XRW2] xk=Search Name xc=0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure PT_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Payment Terms";
        Stored: Record "Payment Terms";
    begin
        Log.Reset();
        StartPT();
        Row.Init();
        Row.Code := 'XRW1';
        Row.Validate(Description, 'NEW');
        Row.SetRange(Code, 'XRW1');
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get('XRW1') then
            Observer.Observe('stored', Stored.Description + '/' + Format(Stored."Last Modified Date Time" = 0DT))
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'B.AI r=XRW1/NEW/No x=XRW1/NEW/Yes xf=[Code: XRW1] xk=Code xc=1');
        Observer.Expect('stored', 'NEW/No');
        Observer.Verify();
    end;

    [Test]
    procedure PT_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Payment Terms";
        Stored: Record "Payment Terms";
    begin
        Log.Reset();
        StartPT();
        Row.Init();
        Row.Code := 'XRW1';
        Row.Validate(Description, 'NEW');
        Row.SetRange(Code, 'XRW1');
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get('XRW1') then
            Observer.Observe('stored', Stored.Description + '/' + Format(Stored."Last Modified Date Time" = 0DT))
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', 'NEW/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PT_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Payment Terms";
        Stored: Record "Payment Terms";
    begin
        Log.Reset();
        StartPT();
        SeedPT('XRW1', 'OLD');
        Row.Get('XRW1');
        Row.Validate(Description, 'NEW');
        Row.SetRange(Code, 'XRW1');
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Stored.SetFilter(Code, 'XRW*');
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Expect('lines', '0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure PT_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Payment Terms";
        Stored: Record "Payment Terms";
    begin
        Log.Reset();
        StartPT();
        SeedPT('XRW1', 'OLD');
        Row.Get('XRW1');
        Row.Validate(Description, 'NEW');
        Row.SetRange(Code, 'XRW1');
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Stored.SetFilter(Code, 'XRW*');
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Expect('lines', '0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure PT_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Payment Terms";
        Stored: Record "Payment Terms";
    begin
        Log.Reset();
        StartPT();
        SeedPT('XRW1', 'A');
        SeedPT('XRW2', 'B');
        Row.SetFilter(Code, 'XRW1|XRW2');
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Stored.SetFilter(Code, 'XRW*');
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Expect('lines', '0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure PM_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Payment Method";
        Stored: Record "Payment Method";
    begin
        Log.Reset();
        StartPM();
        Row.Init();
        Row.Code := 'XRW1';
        Row.Validate(Description, 'NEW');
        Row.SetRange(Code, 'XRW1');
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get('XRW1') then
            Observer.Observe('stored', Stored.Description + '/' + Format(Stored."Last Modified Date Time" = 0DT))
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', 'NEW/No');
        Observer.Verify();
    end;

    [Test]
    procedure PM_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Payment Method";
        Stored: Record "Payment Method";
    begin
        Log.Reset();
        StartPM();
        Row.Init();
        Row.Code := 'XRW1';
        Row.Validate(Description, 'NEW');
        Row.SetRange(Code, 'XRW1');
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get('XRW1') then
            Observer.Observe('stored', Stored.Description + '/' + Format(Stored."Last Modified Date Time" = 0DT))
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', 'NEW/Yes');
        Observer.Verify();
    end;

    [Test]
    procedure PM_Delete_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Payment Method";
        Stored: Record "Payment Method";
    begin
        Log.Reset();
        StartPM();
        SeedPM('XRW1', 'OLD');
        Row.Get('XRW1');
        Row.Validate(Description, 'NEW');
        Row.SetRange(Code, 'XRW1');
        Log.SetMode('on');
        Row.Delete(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Stored.SetFilter(Code, 'XRW*');
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'B.BD r=XRW1/NEW/Yes x=XRW1/NEW/Yes xf=[Code: XRW1] xk=Code xc=1');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure PM_Delete_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Payment Method";
        Stored: Record "Payment Method";
    begin
        Log.Reset();
        StartPM();
        SeedPM('XRW1', 'OLD');
        Row.Get('XRW1');
        Row.Validate(Description, 'NEW');
        Row.SetRange(Code, 'XRW1');
        Log.SetMode('on');
        Row.Delete(false);
        Log.SetMode('');
        ObserveLog(Observer);
        Stored.SetFilter(Code, 'XRW*');
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Expect('lines', '0');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure PM_DeleteAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "Payment Method";
        Stored: Record "Payment Method";
    begin
        Log.Reset();
        StartPM();
        SeedPM('XRW1', 'A');
        SeedPM('XRW2', 'B');
        Row.SetFilter(Code, 'XRW1|XRW2');
        Log.SetMode('on');
        Row.DeleteAll(true);
        Log.SetMode('');
        ObserveLog(Observer);
        Stored.SetFilter(Code, 'XRW*');
        Observer.Observe('rows', Format(Stored.Count()));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'B.BD r=XRW1/A/Yes x=XRW1/A/Yes xf=[Code: XRW1|XRW2] xk=Code xc=2');
        Observer.Expect('l2', 'B.BD r=XRW2/B/Yes x=XRW2/B/Yes xf=[Code: XRW1|XRW2] xk=Code xc=1');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;
}
