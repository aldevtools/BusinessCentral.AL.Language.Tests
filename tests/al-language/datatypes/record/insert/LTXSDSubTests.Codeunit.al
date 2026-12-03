// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Fixtures used: Probe Observer (69160); XApp A tables "XA XSD SubA", "XA XSD SubAM", "XA XSD SubAB", "XA XSD SubABM"
//   (78360-78363), their extensions in XApp A (78364-78367), XApp B (78358, 78359) and this app (78354, 78355,
//   XRecSameDepSubObjects.al), the subscriber codeunits "XA XSD Sub Subs" (78369), "XB XSD Sub Subs" (78357) and
//   "LT XSD Sub Subs" (78353), the log "XA XSD Sub Log" (78368)
// Probe (al-runner issue 6924): XRecSameDepTests.al with subscribers of the table events in XApp A (the table's app), XApp B
//   and the main app: what Rec, xRec and RunTrigger hold in the subscribers and in the triggers, and in which order
//   subscribers and triggers run. Placements of the extensions as in XRecSameDepTests.al: A alone (SubA), A and main (SubAM),
//   A and B (SubAB), A, B and main (SubABM). Each OnBefore subscriber writes Rec.Serial (A + 10000, B + 30000, main + 70000),
//   each OnBefore trigger writes Serial (A + 500, B + 100, main + 400). The subscriber codeunits of B and the main app have
//   lower object ids than XApp A's.
// Calls per table: Insert(true) and Insert(false) after Init, a field set, Validate(Name), SetRange(Name) and
//   SetCurrentKey(Name); Modify, Delete (true and false) and Rename(5) after Get, Validate(Name), a field change,
//   SetRange(Name) and SetCurrentKey(Name); Validate(Name) after Get, a field change, SetRange(Serial) and SetCurrentKey(Name);
//   DeleteAll and ModifyAll(Name, 'Z') (true and false) of two rows with SetFilter("Entry No.") and SetCurrentKey(Name).
// Facts (BC 27.5, 28.5 and 29.0 gave the same values):
//   Order: the OnBefore event subscribers; the OnBefore triggers of the extensions; the table's trigger; the On triggers of
//   the extensions; the OnAfter triggers of the extensions; the OnAfter event subscribers. Subscribers run in the order
//   XApp A, XApp B, the main app (each app depends on the one before it), and so do the extensions, although B's and the main app's object ids are lower than A's.
//   Validate: OnBeforeValidateEvent subscribers, the extensions' OnBeforeValidate, the table's OnValidate, the extensions'
//   OnAfterValidate, OnAfterValidateEvent subscribers; CurrFieldNo is 0.
//   RunTrigger false (Insert, Modify, Delete, DeleteAll, ModifyAll): the subscribers run with RunTrigger = false, no trigger
//   runs. DeleteAll(false) and ModifyAll(false) call the subscribers once per row (row 1, then row 2); their writes are stored.
//   Rec in a subscriber: the caller's record with its filters and current key (ModifyAll: per row, the new value, the
//   caller's filter, current key "Entry No."). A write to Rec in an OnBefore subscriber is seen by the later subscribers and
//   triggers, stored, and seen in the caller's record after the call (Insert, Modify, Delete, Rename, Validate).
//   xRec in the triggers and in the subscribers' xRec parameter (Modify, Rename, Validate): as in XRecSameDepTests.al; the
//   OnBefore subscribers' writes never reach xRec.
// Not measured: an extension or subscriber in a Microsoft app; subscribers with a field name other than Name or no field
//   name on the validate events; a subscriber that raises an error.
// BC versions: 27, 28, 29

codeunit 78356 "LT XSD Sub Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XSD Sub Log";

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    [Test]
    procedure SubA_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubA";
        Stored: Record "XA XSD SubA";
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
        Observer.Observe('after', Format(Row."Entry No.") + '/' + Format(Row.Serial) + '/' + Row.Name);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'SA.BIE r=1/10/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l2', 'SB.BIE r=1/10010/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l3', 'SM.BIE r=1/40010/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l4', 'A.BI r=1/110010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l5', 'T.I r=1/110510/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l6', 'A.I r=1/110510/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l7', 'A.AI r=1/110510/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=1');
        Observer.Expect('l8', 'SA.AIE r=1/110510/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l9', 'SB.AIE r=1/110510/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l10', 'SM.AIE r=1/110510/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('after', '1/110510/NEW');
        Observer.Expect('stored', '110510/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure SubA_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubA";
        Stored: Record "XA XSD SubA";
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
        Observer.Observe('after', Format(Row."Entry No.") + '/' + Format(Row.Serial) + '/' + Row.Name);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'SA.BIE r=1/10/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l2', 'SB.BIE r=1/10010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l3', 'SM.BIE r=1/40010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l4', 'SA.AIE r=1/110010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l5', 'SB.AIE r=1/110010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l6', 'SM.AIE r=1/110010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('after', '1/110010/NEW');
        Observer.Expect('stored', '110010/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure SubAM_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubAM";
        Stored: Record "XA XSD SubAM";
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
        Observer.Observe('after', Format(Row."Entry No.") + '/' + Format(Row.Serial) + '/' + Row.Name);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'SA.BIE r=1/10/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l2', 'SB.BIE r=1/10010/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l3', 'SM.BIE r=1/40010/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l4', 'A.BI r=1/110010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l5', 'M.BI r=1/110510/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l6', 'T.I r=1/110910/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l7', 'A.I r=1/110910/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l8', 'M.I r=1/110910/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l9', 'A.AI r=1/110910/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=1');
        Observer.Expect('l10', 'M.AI r=1/110910/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=1');
        Observer.Expect('l11', 'SA.AIE r=1/110910/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l12', 'SB.AIE r=1/110910/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l13', 'SM.AIE r=1/110910/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('after', '1/110910/NEW');
        Observer.Expect('stored', '110910/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure SubAM_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubAM";
        Stored: Record "XA XSD SubAM";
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
        Observer.Observe('after', Format(Row."Entry No.") + '/' + Format(Row.Serial) + '/' + Row.Name);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'SA.BIE r=1/10/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l2', 'SB.BIE r=1/10010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l3', 'SM.BIE r=1/40010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l4', 'SA.AIE r=1/110010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l5', 'SB.AIE r=1/110010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l6', 'SM.AIE r=1/110010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('after', '1/110010/NEW');
        Observer.Expect('stored', '110010/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure SubAB_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubAB";
        Stored: Record "XA XSD SubAB";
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
        Observer.Observe('after', Format(Row."Entry No.") + '/' + Format(Row.Serial) + '/' + Row.Name);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'SA.BIE r=1/10/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l2', 'SB.BIE r=1/10010/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l3', 'SM.BIE r=1/40010/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l4', 'A.BI r=1/110010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l5', 'B.BI r=1/110510/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l6', 'T.I r=1/110610/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l7', 'A.I r=1/110610/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l8', 'B.I r=1/110610/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l9', 'A.AI r=1/110610/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=1');
        Observer.Expect('l10', 'B.AI r=1/110610/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=1');
        Observer.Expect('l11', 'SA.AIE r=1/110610/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l12', 'SB.AIE r=1/110610/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l13', 'SM.AIE r=1/110610/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('after', '1/110610/NEW');
        Observer.Expect('stored', '110610/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure SubAB_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubAB";
        Stored: Record "XA XSD SubAB";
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
        Observer.Observe('after', Format(Row."Entry No.") + '/' + Format(Row.Serial) + '/' + Row.Name);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'SA.BIE r=1/10/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l2', 'SB.BIE r=1/10010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l3', 'SM.BIE r=1/40010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l4', 'SA.AIE r=1/110010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l5', 'SB.AIE r=1/110010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l6', 'SM.AIE r=1/110010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('after', '1/110010/NEW');
        Observer.Expect('stored', '110010/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure SubABM_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubABM";
        Stored: Record "XA XSD SubABM";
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
        Observer.Observe('after', Format(Row."Entry No.") + '/' + Format(Row.Serial) + '/' + Row.Name);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '16');
        Observer.Expect('l1', 'SA.BIE r=1/10/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l2', 'SB.BIE r=1/10010/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l3', 'SM.BIE r=1/40010/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l4', 'A.BI r=1/110010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l5', 'B.BI r=1/110510/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l6', 'M.BI r=1/110610/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l7', 'T.I r=1/111010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l8', 'A.I r=1/111010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l9', 'B.I r=1/111010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l10', 'M.I r=1/111010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=0');
        Observer.Expect('l11', 'A.AI r=1/111010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=1');
        Observer.Expect('l12', 'B.AI r=1/111010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=1');
        Observer.Expect('l13', 'M.AI r=1/111010/NEW x=1/10/NEW xf=[Name: NEW] xk=Name xc=1');
        Observer.Expect('l14', 'SA.AIE r=1/111010/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l15', 'SB.AIE r=1/111010/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('l16', 'SM.AIE r=1/111010/NEW rf=[Name: NEW] rk=Name rt=Yes');
        Observer.Expect('after', '1/111010/NEW');
        Observer.Expect('stored', '111010/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure SubABM_Insert_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubABM";
        Stored: Record "XA XSD SubABM";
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
        Observer.Observe('after', Format(Row."Entry No.") + '/' + Format(Row.Serial) + '/' + Row.Name);
        if Stored.Get(1) then
            Observer.Observe('stored', Format(Stored.Serial) + '/' + Stored.Name)
        else
            Observer.Observe('stored', 'none');
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'SA.BIE r=1/10/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l2', 'SB.BIE r=1/10010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l3', 'SM.BIE r=1/40010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l4', 'SA.AIE r=1/110010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l5', 'SB.AIE r=1/110010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('l6', 'SM.AIE r=1/110010/NEW rf=[Name: NEW] rk=Name rt=No');
        Observer.Expect('after', '1/110010/NEW');
        Observer.Expect('stored', '110010/NEW');
        Observer.Verify();
    end;

}
