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

codeunit 56859 "LT XSD Sub Tests ModifyAll"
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

    local procedure SeedSubA(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XSD SubA";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure SeedSubAM(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XSD SubAM";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure SeedSubAB(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XSD SubAB";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    local procedure SeedSubABM(EntryNo: Integer; NewSerial: Integer; NewName: Text[30])
    var
        Row: Record "XA XSD SubABM";
    begin
        Row."Entry No." := EntryNo;
        Row.Serial := NewSerial;
        Row.Name := NewName;
        Row.Insert(false);
    end;

    [Test]
    procedure SubA_ModifyAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubA";
        Stored: Record "XA XSD SubA";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSubA(1, 10, 'A');
        SeedSubA(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.ModifyAll(Name, 'Z', true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.FindSet() then
            repeat
                Observer.Observe('row' + Format(Stored."Entry No."), Format(Stored.Serial) + '/' + Stored.Name);
            until Stored.Next() = 0;
        Observer.Expect('lines', '20');
        Observer.Expect('l1', 'SA.BME r=1/10/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l2', 'SB.BME r=1/10010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l3', 'SM.BME r=1/40010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l4', 'A.BM r=1/110010/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l5', 'T.M r=1/110510/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l6', 'A.M r=1/110510/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l7', 'A.AM r=1/110510/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l8', 'SA.AME r=1/110510/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l9', 'SB.AME r=1/110510/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l10', 'SM.AME r=1/110510/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l11', 'SA.BME r=2/20/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l12', 'SB.BME r=2/10020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l13', 'SM.BME r=2/40020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l14', 'A.BM r=2/110020/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l15', 'T.M r=2/110520/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l16', 'A.M r=2/110520/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l17', 'A.AM r=2/110520/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l18', 'SA.AME r=2/110520/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l19', 'SB.AME r=2/110520/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l20', 'SM.AME r=2/110520/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('row1', '110510/Z');
        Observer.Expect('row2', '110520/Z');
        Observer.Verify();
    end;

    [Test]
    procedure SubA_ModifyAll_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubA";
        Stored: Record "XA XSD SubA";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSubA(1, 10, 'A');
        SeedSubA(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.ModifyAll(Name, 'Z', false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.FindSet() then
            repeat
                Observer.Observe('row' + Format(Stored."Entry No."), Format(Stored.Serial) + '/' + Stored.Name);
            until Stored.Next() = 0;
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'SA.BME r=1/10/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l2', 'SB.BME r=1/10010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l3', 'SM.BME r=1/40010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l4', 'SA.AME r=1/110010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l5', 'SB.AME r=1/110010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l6', 'SM.AME r=1/110010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l7', 'SA.BME r=2/20/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l8', 'SB.BME r=2/10020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l9', 'SM.BME r=2/40020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l10', 'SA.AME r=2/110020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l11', 'SB.AME r=2/110020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l12', 'SM.AME r=2/110020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('row1', '110010/Z');
        Observer.Expect('row2', '110020/Z');
        Observer.Verify();
    end;

    [Test]
    procedure SubAM_ModifyAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubAM";
        Stored: Record "XA XSD SubAM";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSubAM(1, 10, 'A');
        SeedSubAM(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.ModifyAll(Name, 'Z', true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.FindSet() then
            repeat
                Observer.Observe('row' + Format(Stored."Entry No."), Format(Stored.Serial) + '/' + Stored.Name);
            until Stored.Next() = 0;
        Observer.Expect('lines', '26');
        Observer.Expect('l1', 'SA.BME r=1/10/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l2', 'SB.BME r=1/10010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l3', 'SM.BME r=1/40010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l4', 'A.BM r=1/110010/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l5', 'M.BM r=1/110510/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l6', 'T.M r=1/110910/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l7', 'A.M r=1/110910/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l8', 'M.M r=1/110910/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l9', 'A.AM r=1/110910/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l10', 'M.AM r=1/110910/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l11', 'SA.AME r=1/110910/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l12', 'SB.AME r=1/110910/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l13', 'SM.AME r=1/110910/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l14', 'SA.BME r=2/20/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l15', 'SB.BME r=2/10020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l16', 'SM.BME r=2/40020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l17', 'A.BM r=2/110020/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l18', 'M.BM r=2/110520/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l19', 'T.M r=2/110920/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l20', 'A.M r=2/110920/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l21', 'M.M r=2/110920/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l22', 'A.AM r=2/110920/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l23', 'M.AM r=2/110920/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l24', 'SA.AME r=2/110920/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l25', 'SB.AME r=2/110920/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l26', 'SM.AME r=2/110920/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('row1', '110910/Z');
        Observer.Expect('row2', '110920/Z');
        Observer.Verify();
    end;

    [Test]
    procedure SubAM_ModifyAll_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubAM";
        Stored: Record "XA XSD SubAM";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSubAM(1, 10, 'A');
        SeedSubAM(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.ModifyAll(Name, 'Z', false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.FindSet() then
            repeat
                Observer.Observe('row' + Format(Stored."Entry No."), Format(Stored.Serial) + '/' + Stored.Name);
            until Stored.Next() = 0;
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'SA.BME r=1/10/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l2', 'SB.BME r=1/10010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l3', 'SM.BME r=1/40010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l4', 'SA.AME r=1/110010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l5', 'SB.AME r=1/110010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l6', 'SM.AME r=1/110010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l7', 'SA.BME r=2/20/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l8', 'SB.BME r=2/10020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l9', 'SM.BME r=2/40020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l10', 'SA.AME r=2/110020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l11', 'SB.AME r=2/110020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l12', 'SM.AME r=2/110020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('row1', '110010/Z');
        Observer.Expect('row2', '110020/Z');
        Observer.Verify();
    end;

    [Test]
    procedure SubAB_ModifyAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubAB";
        Stored: Record "XA XSD SubAB";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSubAB(1, 10, 'A');
        SeedSubAB(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.ModifyAll(Name, 'Z', true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.FindSet() then
            repeat
                Observer.Observe('row' + Format(Stored."Entry No."), Format(Stored.Serial) + '/' + Stored.Name);
            until Stored.Next() = 0;
        Observer.Expect('lines', '26');
        Observer.Expect('l1', 'SA.BME r=1/10/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l2', 'SB.BME r=1/10010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l3', 'SM.BME r=1/40010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l4', 'A.BM r=1/110010/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l5', 'B.BM r=1/110510/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l6', 'T.M r=1/110610/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l7', 'A.M r=1/110610/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l8', 'B.M r=1/110610/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l9', 'A.AM r=1/110610/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l10', 'B.AM r=1/110610/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l11', 'SA.AME r=1/110610/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l12', 'SB.AME r=1/110610/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l13', 'SM.AME r=1/110610/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l14', 'SA.BME r=2/20/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l15', 'SB.BME r=2/10020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l16', 'SM.BME r=2/40020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l17', 'A.BM r=2/110020/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l18', 'B.BM r=2/110520/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l19', 'T.M r=2/110620/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l20', 'A.M r=2/110620/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l21', 'B.M r=2/110620/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l22', 'A.AM r=2/110620/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l23', 'B.AM r=2/110620/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l24', 'SA.AME r=2/110620/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l25', 'SB.AME r=2/110620/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l26', 'SM.AME r=2/110620/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('row1', '110610/Z');
        Observer.Expect('row2', '110620/Z');
        Observer.Verify();
    end;

    [Test]
    procedure SubAB_ModifyAll_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubAB";
        Stored: Record "XA XSD SubAB";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSubAB(1, 10, 'A');
        SeedSubAB(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.ModifyAll(Name, 'Z', false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.FindSet() then
            repeat
                Observer.Observe('row' + Format(Stored."Entry No."), Format(Stored.Serial) + '/' + Stored.Name);
            until Stored.Next() = 0;
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'SA.BME r=1/10/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l2', 'SB.BME r=1/10010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l3', 'SM.BME r=1/40010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l4', 'SA.AME r=1/110010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l5', 'SB.AME r=1/110010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l6', 'SM.AME r=1/110010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l7', 'SA.BME r=2/20/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l8', 'SB.BME r=2/10020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l9', 'SM.BME r=2/40020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l10', 'SA.AME r=2/110020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l11', 'SB.AME r=2/110020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l12', 'SM.AME r=2/110020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('row1', '110010/Z');
        Observer.Expect('row2', '110020/Z');
        Observer.Verify();
    end;

    [Test]
    procedure SubABM_ModifyAll_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubABM";
        Stored: Record "XA XSD SubABM";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSubABM(1, 10, 'A');
        SeedSubABM(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.ModifyAll(Name, 'Z', true);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.FindSet() then
            repeat
                Observer.Observe('row' + Format(Stored."Entry No."), Format(Stored.Serial) + '/' + Stored.Name);
            until Stored.Next() = 0;
        Observer.Expect('lines', '32');
        Observer.Expect('l1', 'SA.BME r=1/10/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l2', 'SB.BME r=1/10010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l3', 'SM.BME r=1/40010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l4', 'A.BM r=1/110010/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l5', 'B.BM r=1/110510/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l6', 'M.BM r=1/110610/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l7', 'T.M r=1/111010/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l8', 'A.M r=1/111010/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l9', 'B.M r=1/111010/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l10', 'M.M r=1/111010/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l11', 'A.AM r=1/111010/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l12', 'B.AM r=1/111010/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l13', 'M.AM r=1/111010/Z x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l14', 'SA.AME r=1/111010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l15', 'SB.AME r=1/111010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l16', 'SM.AME r=1/111010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l17', 'SA.BME r=2/20/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l18', 'SB.BME r=2/10020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l19', 'SM.BME r=2/40020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l20', 'A.BM r=2/110020/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l21', 'B.BM r=2/110520/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l22', 'M.BM r=2/110620/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l23', 'T.M r=2/111020/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l24', 'A.M r=2/111020/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l25', 'B.M r=2/111020/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l26', 'M.M r=2/111020/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l27', 'A.AM r=2/111020/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l28', 'B.AM r=2/111020/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l29', 'M.AM r=2/111020/Z x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2');
        Observer.Expect('l30', 'SA.AME r=2/111020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l31', 'SB.AME r=2/111020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('l32', 'SM.AME r=2/111020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=Yes');
        Observer.Expect('row1', '111010/Z');
        Observer.Expect('row2', '111020/Z');
        Observer.Verify();
    end;

    [Test]
    procedure SubABM_ModifyAll_False()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XSD SubABM";
        Stored: Record "XA XSD SubABM";
    begin
        Log.Reset();
        Row.DeleteAll();
        SeedSubABM(1, 10, 'A');
        SeedSubABM(2, 20, 'B');
        Row.SetFilter("Entry No.", '1..2');
        Row.SetCurrentKey(Name);
        Log.SetMode('on');
        Row.ModifyAll(Name, 'Z', false);
        Log.SetMode('');
        ObserveLog(Observer);
        if Stored.FindSet() then
            repeat
                Observer.Observe('row' + Format(Stored."Entry No."), Format(Stored.Serial) + '/' + Stored.Name);
            until Stored.Next() = 0;
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'SA.BME r=1/10/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l2', 'SB.BME r=1/10010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l3', 'SM.BME r=1/40010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l4', 'SA.AME r=1/110010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l5', 'SB.AME r=1/110010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l6', 'SM.AME r=1/110010/Z rf=[Entry No.: 1..2] rk=Entry No. x=1/10/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l7', 'SA.BME r=2/20/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l8', 'SB.BME r=2/10020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l9', 'SM.BME r=2/40020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l10', 'SA.AME r=2/110020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l11', 'SB.AME r=2/110020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('l12', 'SM.AME r=2/110020/Z rf=[Entry No.: 1..2] rk=Entry No. x=2/20/Z xf=[Entry No.: 1..2] xk=Entry No. xc=2 rt=No');
        Observer.Expect('row1', '110010/Z');
        Observer.Expect('row2', '110020/Z');
        Observer.Verify();
    end;
}
