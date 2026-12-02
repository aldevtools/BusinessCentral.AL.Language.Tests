// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecMsMultiAppsObjects.al (81765-81766, 81770-81775, 81777-81778); XApp A
//   tables "XA XRM Multi3" (81780) and "XA XRM Multi4" (81781) and the log "XA XRM Log" (81782); table extensions in XApp B
//   (81785-81789), XApp C (81790-81791) and XApp D (81795-81798); for the order cells "XA XRM Order" (81804, XApp A) and its
//   extensions in XApp B (81805), D (81806), M (81807), F (81808), C (81809) and this app (81810, XRecMsMultiAppsObjects.al); Base Application tables Standard Text, Warehouse Class and Special
//   Equipment (codes XRM1 to XRM5 only, written inside the tests)
// Probe (al-runner issues 6924, 9180, 9206): what xRec holds in the insert and delete triggers of two, three and four table
//   extensions from different apps: "XA XRM Multi3" (XApp A) extended by XApp B, XApp D and this app; "XA XRM Multi4" (XApp A)
//   extended by XApp B, C, D and this app; three Microsoft tables of Base Application: Warehouse Class extended by XApp B and this
//   app (two extensions), Special Equipment extended by XApp B, D and this app (three extensions), Standard Text extended by
//   XApp B, C, D and this app (four extensions). The log shows the order in which the extensions' OnBeforeInsert, OnInsert,
//   OnAfterInsert (and the delete triggers) and the table's own trigger run, and Rec, xRec, a local procedure's xRec (lp) and a
//   table procedure's xRec (rp) in each. Calls: Insert(true), Insert(), Insert(false), Delete(true), DeleteAll(true); this app's
//   extension writing Rec, assigning xRec := Rec or writing a field of xRec in its OnBefore trigger; subscribers;
//   RecordRef.Insert(true); TestPage.OpenNew. Order cells: "XA XRM Order" extended by six apps, Insert(true) and Delete(true).
//   B, D, M and F depend on XApp A only and not on each other; C depends on A, B and D; this app on A, B and C. App ids:
//   M 0b3f.., C 0df0.., this app a1b2.., B c87c.., D e92b.., F f2a8..; publishers: B Zulu, C Bravo, D Mike, M Echo, F Whiskey.
// Facts (BC 27.5, 28.5 and 29.0 gave the same values): with extensions from several apps, each trigger kind runs the extensions in
//   the same app order (in the corpus CI app set: XApp B, XApp D, XApp C, then this app), and the table's own OnInsert/OnDelete runs
//   between the OnBefore and the On triggers of the extensions, the same for XApp A's tables and for the three Microsoft tables
//   with two, three and four extensions. xRec is the copy of Rec taken before the first trigger; an extension's write to Rec, its
//   xRec := Rec and its write to an xRec field are seen only by the triggers that run after it, also across apps.
//   Order across six apps (Insert_True_XAOrder_SixApps, Delete_True_XAOrder_SixApps; measured locally on 27.5, 28.5 and 29.0 with
//   the same app ids and dependencies): XApp M, XApp B, XApp D, XApp C, this app, XApp F, for every trigger kind, with the table's
//   own trigger between OnBefore and On. That fits one rule: apps visited in app id order (as text), each app after the apps it
//   depends on (depth first). It does not fit app id order alone (C would run first), dependency level (F would run before C and
//   this app), app name (B, D, F, M) or publisher (Echo, Mike, Whiskey, Zulu). A "smallest ready app id first" topological sort
//   gives the same order locally but not in the corpus app set, where XApp B also depends on the fixture app (f1e2..) and that sort
//   would run D before B; corpus CI runs B before D. Not separated: whether the dependencies of one app are visited in app id order or in app.json order (C
//   lists B before D, and B's id is lower too).
// Not measured: xRec in a Microsoft table's own OnInsert and OnDelete (Standard Text, Warehouse Class and Special Equipment raise
//   no event that hands their trigger's xRec out, and their code cannot be changed; Customer's OnAfterOnInsert is measured in
//   XRecMsMultiCustTests.al); Insert and Delete of a normal (not temporary) record inside a TryFunction (the test session runs
//   with DisableWriteInsideTryFunctions, so the write is an error before any trigger runs; the temporary record is measured in
//   XRecMsMultiThreeTests.al); Modify and Rename (other probes).
// BC versions: 27, 28, 29

codeunit 81776 "LT XRM Apps Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XRM Log";

    local procedure Start()
    var
        Multi3: Record "XA XRM Multi3";
        Multi4: Record "XA XRM Multi4";
        StdText: Record "Standard Text";
        WhseClass: Record "Warehouse Class";
        SpecEquip: Record "Special Equipment";
    begin
        Multi3.DeleteAll();
        Multi4.DeleteAll();
        StdText.SetFilter(Code, 'XRM*');
        StdText.DeleteAll(false);
        WhseClass.SetFilter(Code, 'XRM*');
        WhseClass.DeleteAll(false);
        SpecEquip.SetFilter(Code, 'XRM*');
        SpecEquip.DeleteAll(false);
        Log.Reset();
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
    procedure Multi3_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi3";
    begin
        Start();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'D.3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'M.3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'T3.I r=1/42/A x=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'B.3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'D.3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'M.3.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'B.3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'D.3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l10', 'M.3.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Multi3_Insert_True_ExtWritesName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi3";
    begin
        Start();
        Log.SetMode('extwrite');
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '10');
        Observer.Expect('l1', 'B.3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'D.3.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'M.3.BI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'T3.I r=1/42/EXTW x=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'B.3.I r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'D.3.I r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'M.3.I r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'B.3.AI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'D.3.AI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l10', 'M.3.AI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Multi4_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'B.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'D.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'C.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'M.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'T4.I r=1/42/A x=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'B.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'D.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'C.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'M.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l10', 'B.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l11', 'D.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l12', 'C.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l13', 'M.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Multi4_Insert_True_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Log.SetSubs(true);
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('l1', 'S4.BI r=1/42/A rt=Yes rp=1/42/A');
        Observer.Expect('l2', 'B.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'D.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'C.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'M.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'T4.I r=1/42/A x=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'B.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'D.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'C.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l10', 'M.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l11', 'B.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l12', 'D.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l13', 'C.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l14', 'M.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l15', 'S4.AI r=1/42/A rt=Yes rp=1/42/A');
        Observer.Verify();
    end;

    [Test]
    procedure Multi4_Insert_NoArg_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Log.SetSubs(true);
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert();
        ObserveLog(Observer);
        Observer.Observe('stored', Format(Row.Count()));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S4.BI r=1/42/A rt=No rp=1/42/A');
        Observer.Expect('l2', 'S4.AI r=1/42/A rt=No rp=1/42/A');
        Observer.Expect('stored', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Multi4_Insert_False_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Log.SetSubs(true);
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(false);
        ObserveLog(Observer);
        Observer.Observe('stored', Format(Row.Count()));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'S4.BI r=1/42/A rt=No rp=1/42/A');
        Observer.Expect('l2', 'S4.AI r=1/42/A rt=No rp=1/42/A');
        Observer.Expect('stored', '1');
        Observer.Verify();
    end;


    [Test]
    procedure Multi4_Insert_True_ExtWritesName()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Log.SetMode('extwrite');
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('caller', Log.Fmt(Format(Row."Entry No."), Format(Row.Serial), Row.Name));
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'B.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'D.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'C.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'M.4.BI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l5', 'T4.I r=1/42/EXTW x=1/42/A rp=1/42/A');
        Observer.Expect('l6', 'B.4.I r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l7', 'D.4.I r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l8', 'C.4.I r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l9', 'M.4.I r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l10', 'B.4.AI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l11', 'D.4.AI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l12', 'C.4.AI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l13', 'M.4.AI r=1/42/EXTW x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('caller', '1/42/EXTW');
        Observer.Verify();
    end;

    [Test]
    procedure Multi4_Insert_True_ExtAssignsXRecFromRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Log.SetMode('assign');
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'B.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l2', 'D.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l3', 'C.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l4', 'M.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l5', 'T4.I r=1/42/A x=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l6', 'B.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l7', 'D.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l8', 'C.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l9', 'M.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l10', 'B.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l11', 'D.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l12', 'C.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l13', 'M.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xs0=No rs0=No se=Yes sref=No');
        Observer.Verify();
    end;


    [Test]
    procedure Multi4_Insert_True_ExtWritesXRecField()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Log.SetMode('xwrite');
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'B.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l2', 'D.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l3', 'C.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A');
        Observer.Expect('l4', 'M.4.BI r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l5', 'T4.I r=1/42/A x=1/42/XW rp=1/42/XW');
        Observer.Expect('l6', 'B.4.I r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l7', 'D.4.I r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l8', 'C.4.I r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l9', 'M.4.I r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l10', 'B.4.AI r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l11', 'D.4.AI r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l12', 'C.4.AI r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Expect('l13', 'M.4.AI r=1/42/A x=1/42/XW lp=1/42/XW rp=1/42/XW');
        Observer.Verify();
    end;

    [Test]
    procedure Multi4_Insert_True_CallerFilter_Filters()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Multi4";
    begin
        Start();
        Log.SetMode('filters');
        Row.SetRange(Serial, 40, 50);
        Row.SetCurrentKey(Name);
        Row.Init();
        Row."Entry No." := 1;
        Row.Serial := 42;
        Row.Name := 'A';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'B.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Name rk=Name xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l2', 'D.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Name rk=Name xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l3', 'C.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Name rk=Name xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l4', 'M.4.BI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Name rk=Name xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l5', 'T4.I r=1/42/A x=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Name rk=Name xa=Yes xg=0');
        Observer.Expect('l6', 'B.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Name rk=Name xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l7', 'D.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Name rk=Name xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l8', 'C.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Name rk=Name xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l9', 'M.4.I r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Name rk=Name xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l10', 'B.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Name rk=Name xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l11', 'D.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Name rk=Name xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l12', 'C.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Name rk=Name xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Expect('l13', 'M.4.AI r=1/42/A x=1/42/A lp=1/42/A rp=1/42/A xf=[Serial: 40..50] rf=[Serial: 40..50] xk=Name rk=Name xa=Yes ra=Yes xg=0 rg=0 x2=[]');
        Observer.Verify();
    end;

    [Test]
    procedure StdText_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        StdText.Init();
        StdText.Code := 'XRM1';
        StdText.Description := 'A';
        StdText.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'B.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l2', 'D.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l3', 'C.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l4', 'M.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l5', 'B.S.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l6', 'D.S.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l7', 'C.S.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l8', 'M.S.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l9', 'B.S.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l10', 'D.S.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l11', 'C.S.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l12', 'M.S.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Verify();
    end;

    [Test]
    procedure StdText_Insert_True_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        Log.SetSubs(true);
        StdText.Init();
        StdText.Code := 'XRM1';
        StdText.Description := 'A';
        StdText.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '14');
        Observer.Expect('l1', 'SS.BI r=XRM1/A/ rt=Yes');
        Observer.Expect('l2', 'B.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l3', 'D.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l4', 'C.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l5', 'M.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l6', 'B.S.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l7', 'D.S.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l8', 'C.S.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l9', 'M.S.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l10', 'B.S.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l11', 'D.S.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l12', 'C.S.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l13', 'M.S.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l14', 'SS.AI r=XRM1/A/ rt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StdText_Insert_NoArg_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        Log.SetSubs(true);
        StdText.Init();
        StdText.Code := 'XRM1';
        StdText.Description := 'A';
        StdText.Insert();
        ObserveLog(Observer);
        Observer.Observe('stored', Format(StdText.Get('XRM1')));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'SS.BI r=XRM1/A/ rt=No');
        Observer.Expect('l2', 'SS.AI r=XRM1/A/ rt=No');
        Observer.Expect('stored', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure StdText_Insert_False_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        Log.SetSubs(true);
        StdText.Init();
        StdText.Code := 'XRM1';
        StdText.Description := 'A';
        StdText.Insert(false);
        ObserveLog(Observer);
        Observer.Observe('stored', Format(StdText.Get('XRM1')));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'SS.BI r=XRM1/A/ rt=No');
        Observer.Expect('l2', 'SS.AI r=XRM1/A/ rt=No');
        Observer.Expect('stored', 'Yes');
        Observer.Verify();
    end;


    [Test]
    procedure StdText_Insert_True_ExtWritesDescription()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        Log.SetMode('extwrite');
        StdText.Init();
        StdText.Code := 'XRM1';
        StdText.Description := 'A';
        StdText.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('caller', StdText.Code + '/' + StdText.Description);
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'B.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l2', 'D.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l3', 'C.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l4', 'M.S.BI r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l5', 'B.S.I r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l6', 'D.S.I r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l7', 'C.S.I r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l8', 'M.S.I r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l9', 'B.S.AI r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l10', 'D.S.AI r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l11', 'C.S.AI r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l12', 'M.S.AI r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('caller', 'XRM1/EXTW');
        Observer.Verify();
    end;

    [Test]
    procedure StdText_Insert_True_ExtAssignsXRecFromRec()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        Log.SetMode('assign');
        StdText.Init();
        StdText.Code := 'XRM1';
        StdText.Description := 'A';
        StdText.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'B.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l2', 'D.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l3', 'C.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l4', 'M.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l5', 'B.S.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l6', 'D.S.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l7', 'C.S.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l8', 'M.S.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l9', 'B.S.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l10', 'D.S.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l11', 'C.S.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l12', 'M.S.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Verify();
    end;

    [Test]
    procedure StdText_Insert_True_ExtWritesXRecField()
    var
        Observer: Codeunit "Probe Observer";
        StdText: Record "Standard Text";
    begin
        Start();
        Log.SetMode('xwrite');
        StdText.Init();
        StdText.Code := 'XRM1';
        StdText.Description := 'A';
        StdText.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('l1', 'B.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l2', 'D.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l3', 'C.S.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l4', 'M.S.BI r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l5', 'B.S.I r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l6', 'D.S.I r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l7', 'C.S.I r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l8', 'M.S.I r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l9', 'B.S.AI r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l10', 'D.S.AI r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l11', 'C.S.AI r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l12', 'M.S.AI r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Verify();
    end;

    [Test]
    procedure Whse_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        WhseClass: Record "Warehouse Class";
    begin
        Start();
        WhseClass.Init();
        WhseClass.Code := 'XRM1';
        WhseClass.Description := 'A';
        WhseClass.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.W.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l2', 'M.W.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l3', 'B.W.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l4', 'M.W.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l5', 'B.W.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l6', 'M.W.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Verify();
    end;

    [Test]
    procedure Whse_Insert_True_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        WhseClass: Record "Warehouse Class";
    begin
        Start();
        Log.SetSubs(true);
        WhseClass.Init();
        WhseClass.Code := 'XRM1';
        WhseClass.Description := 'A';
        WhseClass.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'SW.BI r=XRM1/A/ rt=Yes');
        Observer.Expect('l2', 'B.W.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l3', 'M.W.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l4', 'B.W.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l5', 'M.W.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l6', 'B.W.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l7', 'M.W.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l8', 'SW.AI r=XRM1/A/ rt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Whse_Insert_NoArg_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        WhseClass: Record "Warehouse Class";
    begin
        Start();
        Log.SetSubs(true);
        WhseClass.Init();
        WhseClass.Code := 'XRM1';
        WhseClass.Description := 'A';
        WhseClass.Insert();
        ObserveLog(Observer);
        Observer.Observe('stored', Format(WhseClass.Get('XRM1')));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'SW.BI r=XRM1/A/ rt=No');
        Observer.Expect('l2', 'SW.AI r=XRM1/A/ rt=No');
        Observer.Expect('stored', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Whse_Insert_False_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        WhseClass: Record "Warehouse Class";
    begin
        Start();
        Log.SetSubs(true);
        WhseClass.Init();
        WhseClass.Code := 'XRM1';
        WhseClass.Description := 'A';
        WhseClass.Insert(false);
        ObserveLog(Observer);
        Observer.Observe('stored', Format(WhseClass.Get('XRM1')));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'SW.BI r=XRM1/A/ rt=No');
        Observer.Expect('l2', 'SW.AI r=XRM1/A/ rt=No');
        Observer.Expect('stored', 'Yes');
        Observer.Verify();
    end;


    [Test]
    procedure Whse_Insert_True_ExtWritesDescription()
    var
        Observer: Codeunit "Probe Observer";
        WhseClass: Record "Warehouse Class";
    begin
        Start();
        Log.SetMode('extwrite');
        WhseClass.Init();
        WhseClass.Code := 'XRM1';
        WhseClass.Description := 'A';
        WhseClass.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('caller', WhseClass.Code + '/' + WhseClass.Description);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.W.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l2', 'M.W.BI r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l3', 'B.W.I r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l4', 'M.W.I r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l5', 'B.W.AI r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l6', 'M.W.AI r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('caller', 'XRM1/EXTW');
        Observer.Verify();
    end;

    [Test]
    procedure Whse_Insert_True_ExtAssignsXRecFromRec()
    var
        Observer: Codeunit "Probe Observer";
        WhseClass: Record "Warehouse Class";
    begin
        Start();
        Log.SetMode('assign');
        WhseClass.Init();
        WhseClass.Code := 'XRM1';
        WhseClass.Description := 'A';
        WhseClass.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.W.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l2', 'M.W.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l3', 'B.W.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l4', 'M.W.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l5', 'B.W.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l6', 'M.W.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Verify();
    end;

    [Test]
    procedure Whse_Insert_True_ExtWritesXRecField()
    var
        Observer: Codeunit "Probe Observer";
        WhseClass: Record "Warehouse Class";
    begin
        Start();
        Log.SetMode('xwrite');
        WhseClass.Init();
        WhseClass.Code := 'XRM1';
        WhseClass.Description := 'A';
        WhseClass.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'B.W.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l2', 'M.W.BI r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l3', 'B.W.I r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l4', 'M.W.I r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l5', 'B.W.AI r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l6', 'M.W.AI r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Verify();
    end;

    [Test]
    procedure Spec_Insert_True()
    var
        Observer: Codeunit "Probe Observer";
        SpecEquip: Record "Special Equipment";
    begin
        Start();
        SpecEquip.Init();
        SpecEquip.Code := 'XRM1';
        SpecEquip.Description := 'A';
        SpecEquip.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.Q.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l2', 'D.Q.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l3', 'M.Q.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l4', 'B.Q.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l5', 'D.Q.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l6', 'M.Q.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l7', 'B.Q.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l8', 'D.Q.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l9', 'M.Q.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Verify();
    end;

    [Test]
    procedure Spec_Insert_True_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        SpecEquip: Record "Special Equipment";
    begin
        Start();
        Log.SetSubs(true);
        SpecEquip.Init();
        SpecEquip.Code := 'XRM1';
        SpecEquip.Description := 'A';
        SpecEquip.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('l1', 'SQ.BI r=XRM1/A/ rt=Yes');
        Observer.Expect('l2', 'B.Q.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l3', 'D.Q.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l4', 'M.Q.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l5', 'B.Q.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l6', 'D.Q.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l7', 'M.Q.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l8', 'B.Q.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l9', 'D.Q.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l10', 'M.Q.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l11', 'SQ.AI r=XRM1/A/ rt=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Spec_Insert_NoArg_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        SpecEquip: Record "Special Equipment";
    begin
        Start();
        Log.SetSubs(true);
        SpecEquip.Init();
        SpecEquip.Code := 'XRM1';
        SpecEquip.Description := 'A';
        SpecEquip.Insert();
        ObserveLog(Observer);
        Observer.Observe('stored', Format(SpecEquip.Get('XRM1')));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'SQ.BI r=XRM1/A/ rt=No');
        Observer.Expect('l2', 'SQ.AI r=XRM1/A/ rt=No');
        Observer.Expect('stored', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Spec_Insert_False_Subscribers()
    var
        Observer: Codeunit "Probe Observer";
        SpecEquip: Record "Special Equipment";
    begin
        Start();
        Log.SetSubs(true);
        SpecEquip.Init();
        SpecEquip.Code := 'XRM1';
        SpecEquip.Description := 'A';
        SpecEquip.Insert(false);
        ObserveLog(Observer);
        Observer.Observe('stored', Format(SpecEquip.Get('XRM1')));
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'SQ.BI r=XRM1/A/ rt=No');
        Observer.Expect('l2', 'SQ.AI r=XRM1/A/ rt=No');
        Observer.Expect('stored', 'Yes');
        Observer.Verify();
    end;


    [Test]
    procedure Spec_Insert_True_ExtWritesDescription()
    var
        Observer: Codeunit "Probe Observer";
        SpecEquip: Record "Special Equipment";
    begin
        Start();
        Log.SetMode('extwrite');
        SpecEquip.Init();
        SpecEquip.Code := 'XRM1';
        SpecEquip.Description := 'A';
        SpecEquip.Insert(true);
        ObserveLog(Observer);
        Observer.Observe('caller', SpecEquip.Code + '/' + SpecEquip.Description);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.Q.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l2', 'D.Q.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l3', 'M.Q.BI r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l4', 'B.Q.I r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l5', 'D.Q.I r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l6', 'M.Q.I r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l7', 'B.Q.AI r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l8', 'D.Q.AI r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l9', 'M.Q.AI r=XRM1/EXTW/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('caller', 'XRM1/EXTW');
        Observer.Verify();
    end;

    [Test]
    procedure Spec_Insert_True_ExtAssignsXRecFromRec()
    var
        Observer: Codeunit "Probe Observer";
        SpecEquip: Record "Special Equipment";
    begin
        Start();
        Log.SetMode('assign');
        SpecEquip.Init();
        SpecEquip.Code := 'XRM1';
        SpecEquip.Description := 'A';
        SpecEquip.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.Q.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l2', 'D.Q.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=Yes rs0=No se=No sref=Yes');
        Observer.Expect('l3', 'M.Q.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l4', 'B.Q.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l5', 'D.Q.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l6', 'M.Q.I r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l7', 'B.Q.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l8', 'D.Q.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Expect('l9', 'M.Q.AI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/ xs0=No rs0=No se=Yes sref=No');
        Observer.Verify();
    end;

    [Test]
    procedure Spec_Insert_True_ExtWritesXRecField()
    var
        Observer: Codeunit "Probe Observer";
        SpecEquip: Record "Special Equipment";
    begin
        Start();
        Log.SetMode('xwrite');
        SpecEquip.Init();
        SpecEquip.Code := 'XRM1';
        SpecEquip.Description := 'A';
        SpecEquip.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('l1', 'B.Q.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l2', 'D.Q.BI r=XRM1/A/ x=XRM1/A/ lp=XRM1/A/');
        Observer.Expect('l3', 'M.Q.BI r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l4', 'B.Q.I r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l5', 'D.Q.I r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l6', 'M.Q.I r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l7', 'B.Q.AI r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l8', 'D.Q.AI r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Expect('l9', 'M.Q.AI r=XRM1/A/ x=XRM1/XW/ lp=XRM1/XW/');
        Observer.Verify();
    end;

    // Added in review round 1: the order of the extension triggers of "XA XRM Order" (XApp A), extended by B, D, M and F (no
    // dependency path between them), C (depends on B and D) and the main app (L). See XApp A's XrmXaObjects.al for the
    // order each candidate rule predicts.

    [Test]
    procedure Insert_True_XAOrder_SixApps()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XRM Order";
    begin
        Row.DeleteAll();
        Log.Reset();
        Row.Init();
        Row."Entry No." := 1;
        Row.Name := 'N';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '19');
        Observer.Expect('l1', 'M.BI x=N');
        Observer.Expect('l2', 'B.BI x=N');
        Observer.Expect('l3', 'D.BI x=N');
        Observer.Expect('l4', 'C.BI x=N');
        Observer.Expect('l5', 'L.BI x=N');
        Observer.Expect('l6', 'F.BI x=N');
        Observer.Expect('l7', 'T.I x=N');
        Observer.Expect('l8', 'M.I x=N');
        Observer.Expect('l9', 'B.I x=N');
        Observer.Expect('l10', 'D.I x=N');
        Observer.Expect('l11', 'C.I x=N');
        Observer.Expect('l12', 'L.I x=N');
        Observer.Expect('l13', 'F.I x=N');
        Observer.Expect('l14', 'M.AI x=N');
        Observer.Expect('l15', 'B.AI x=N');
        Observer.Expect('l16', 'D.AI x=N');
        Observer.Expect('l17', 'C.AI x=N');
        Observer.Expect('l18', 'L.AI x=N');
        Observer.Expect('l19', 'F.AI x=N');
        Observer.Verify();
    end;
}
