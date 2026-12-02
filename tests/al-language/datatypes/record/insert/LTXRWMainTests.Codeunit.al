// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecPartialObjects.al (tables 78270-78277, extensions 78278-78285,
//   subscribers 78287, log 78288)
// Probe (al-runner issue 6924): the contrast of XRecPartialDepTests.al with the table and its one extension in this app:
//   the extension declares only OnBeforeInsert, only OnInsert, only OnAfterInsert, only OnBeforeDelete, only OnDelete, only
//   OnAfterDelete, no trigger (a field only) or all six.
// Calls per table: Insert(true) and Insert(false) after Init, a field set, Validate(Name), SetRange(Name) and SetCurrentKey(Name);
//   Delete(true) and Delete(false) after Get, Validate(Name), a field change, SetRange(Name) and SetCurrentKey(Name); DeleteAll(true)
//   of two rows with SetFilter("Entry No.") and SetCurrentKey(Name); Insert(true) and Delete(true) with an
//   OnBeforeInsertEvent/OnBeforeDeleteEvent subscriber of this app that writes Rec (tests *_SubscriberWrites).
// Facts (BC 27.5, 28.5 and 29.0 gave the same values; the same as with the extension in a dependency app):
//   In every trigger that exists (the table's OnInsert/OnDelete and every declared extension trigger) xRec is a copy of Rec as
//   the caller passed it: the unsaved Validate and field change, the caller's filters and current key (xRec.Count counts with
//   those filters at that moment). DeleteAll(true): per row, xRec is the row as read, with the caller's filter and key. The
//   trigger set does not change this: one trigger, no trigger, some triggers or all six; one, two or three extensions.
//   A write to Rec in an extension's OnBeforeInsert/OnBeforeDelete is seen in Rec by the later triggers, never in xRec.
//   Insert(false) and Delete(false) run no table or extension trigger.
//   A subscriber's write in OnBeforeInsertEvent/OnBeforeDeleteEvent is seen in Rec, never in xRec, also when the extension
//   declares no trigger.
// Not measured: Modify and Rename (other probes); a write to xRec or xRec := Rec in an extension (XRecMsMulti*Tests.al);
//   subscribers with Insert(false)/Delete(false); Insert and Delete of a normal record inside a TryFunction (the test session
//   runs with DisableWriteInsideTryFunctions).
// BC versions: 27, 28, 29

codeunit 78290 "LT XRW Main Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XRW Log";

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    [Test]
    procedure MainBI_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M BI";
        Stored: Record "LT XRW M BI";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'M.BI r=1/10/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l2', 'T.I r=1/410/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('stored', '410/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainBI_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M BI";
        Stored: Record "LT XRW M BI";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', '10/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainBI_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M BI";
        Stored: Record "LT XRW M BI";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'S.BIE r=1/10/NEW rt=Yes');
        Observer.Expect('l2', 'M.BI r=1/1010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l3', 'T.I r=1/1410/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('stored', '1410/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainI_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M I";
        Stored: Record "LT XRW M I";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'T.I r=1/10/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l2', 'M.I r=1/10/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('stored', '10/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainI_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M I";
        Stored: Record "LT XRW M I";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', '10/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainI_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M I";
        Stored: Record "LT XRW M I";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'S.BIE r=1/10/NEW rt=Yes');
        Observer.Expect('l2', 'T.I r=1/1010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l3', 'M.I r=1/1010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('stored', '1010/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainAI_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M AI";
        Stored: Record "LT XRW M AI";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'T.I r=1/10/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l2', 'M.AI r=1/10/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=1');
        Observer.Expect('stored', '10/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainAI_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M AI";
        Stored: Record "LT XRW M AI";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', '10/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainAI_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M AI";
        Stored: Record "LT XRW M AI";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '3');
        Observer.Expect('l1', 'S.BIE r=1/10/NEW rt=Yes');
        Observer.Expect('l2', 'T.I r=1/1010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l3', 'M.AI r=1/1010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=1');
        Observer.Expect('stored', '1010/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainBD_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M BD";
        Stored: Record "LT XRW M BD";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T.I r=1/10/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('stored', '10/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainBD_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M BD";
        Stored: Record "LT XRW M BD";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', '10/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainBD_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M BD";
        Stored: Record "LT XRW M BD";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S.BIE r=1/10/NEW rt=Yes');
        Observer.Expect('l2', 'T.I r=1/1010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('stored', '1010/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainD_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M D";
        Stored: Record "LT XRW M D";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T.I r=1/10/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('stored', '10/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainD_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M D";
        Stored: Record "LT XRW M D";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', '10/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainD_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M D";
        Stored: Record "LT XRW M D";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S.BIE r=1/10/NEW rt=Yes');
        Observer.Expect('l2', 'T.I r=1/1010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('stored', '1010/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainAD_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M AD";
        Stored: Record "LT XRW M AD";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T.I r=1/10/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('stored', '10/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainAD_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M AD";
        Stored: Record "LT XRW M AD";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', '10/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainAD_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M AD";
        Stored: Record "LT XRW M AD";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S.BIE r=1/10/NEW rt=Yes');
        Observer.Expect('l2', 'T.I r=1/1010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('stored', '1010/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainNone_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M None";
        Stored: Record "LT XRW M None";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '1');
        Observer.Expect('l1', 'T.I r=1/10/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('stored', '10/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainNone_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M None";
        Stored: Record "LT XRW M None";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', '10/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainNone_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M None";
        Stored: Record "LT XRW M None";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S.BIE r=1/10/NEW rt=Yes');
        Observer.Expect('l2', 'T.I r=1/1010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('stored', '1010/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainSix_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M Six";
        Stored: Record "LT XRW M Six";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '4');
        Observer.Expect('l1', 'M.BI r=1/10/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l2', 'T.I r=1/410/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l3', 'M.I r=1/410/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l4', 'M.AI r=1/410/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=1');
        Observer.Expect('stored', '410/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainSix_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M Six";
        Stored: Record "LT XRW M Six";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.Insert(false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '0');
        Observer.Expect('stored', '10/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure MainSix_Insert_True_SubscriberWrites()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT XRW M Six";
        Stored: Record "LT XRW M Six";
    begin
        Log.Reset();
        Row.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 10;
        Row.Validate(Name, 'NEW');
        Row.SetRange(Name, 'NEW');
        Row.SetCurrentKey(Name);
        Log.SetMode('subw');
        Row.Insert(true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '5');
        Observer.Expect('l1', 'S.BIE r=1/10/NEW rt=Yes');
        Observer.Expect('l2', 'M.BI r=1/1010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l3', 'T.I r=1/1410/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l4', 'M.I r=1/1410/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l5', 'M.AI r=1/1410/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=1');
        Observer.Expect('stored', '1410/NEW');
        Observer.Verify();
    end;
}
