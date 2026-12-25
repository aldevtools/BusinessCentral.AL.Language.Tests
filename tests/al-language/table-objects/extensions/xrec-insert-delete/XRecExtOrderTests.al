// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A tables "XA XTO <cell>" (52360-52371) and the log "XA XTO Log" (52373); table extensions in
//   XApp B (52400-52420, 52600, 52602), XApp D (52480-52504, 52601, 52603), XApp C (52440-52462, 52604-52605) and this app (XRecExtOrderObjects.al,
//   52540-52561, 52606-52607); Base Application table Territory (rows with codes XTO.. only, deleted at the start of the MsTable tests)
// Probe (al-runner PR 10249 round 1, findings H1 and H2; issue 9785; follow-up to the Many8 and Many10 cells of XRecMsTablesTests.al):
//   the run order of OnBeforeInsert, OnAfterInsert and OnAfterDelete across table extensions in several apps, and xRec in them, over
//   layouts the Many8/Many10 cells did not run. Extensions per app, in the order B, D, C, main app:
//   TwoApps 0,2,2,0; ThreeApps 2,2,2,0; ThreeAppsMain 0,2,2,2; Mixed 1,2,1,2; OneInMain 2,2,2,1; MsTable 2,2,2,2 on Territory (Base
//   Application, no other extension of it in the corpus apps); Interleaved 2,2,2,2 with ids B1 < D1 < B2 < D2 < C1 < C2 < M1 < M2;
//   ManyPerApp 4,4,4,4; NameRev 2,2,2,2 where within each app the lower id has the later name (and comes second in the file);
//   XOneEach 1,1,1,2; XMixed 1,2,1,3; XOneDeclares 2,2,2,2 where only the main app's first extension declares a trigger (OnAfterInsert,
//   OnAfterDelete) and the other seven are empty; XOnePerAppOnInsert 2,2,2,2 where the first extension of each app also declares OnInsert
//   and OnDelete. Every other extension declares OnBeforeInsert, OnAfterInsert and OnAfterDelete. Ids ascend B < C < D < main app
//   (except Interleaved), so app order and id order differ. Insert(true) of a record the caller validated (Name = CALLER), and
//   Delete(true) after Get. Order cells observe the tags in run order and the r= (Rec) and x= (xRec) texts per line; X cells observe each line.
// Facts (BC 27.5, 28.5 and 29.0 gave the same values, in a standalone app set with the same app ids, names, publishers and
//   dependencies as XApp A, B, C, D and this app):
//   - Order: apps run in the order B, D, C, main app in every layout (2, 3 and 4 apps, 1 to 4 extensions per app, apps with one next to
//     apps with several, a table in XApp A or in the Base Application, interleaved ids); within an app, extensions run in object id order
//     (NameRev: id order, not name order and not file order). OnBeforeInsert of every extension, then the table's OnInsert, then the
//     extensions' OnInsert (XOnePerAppOnInsert, same app and id order), then OnAfterInsert in the same order. Delete: the table's OnDelete,
//     then the extensions' OnDelete, then OnAfterDelete in the same order. No OnBeforeDelete was declared.
//   - xRec on Insert(true): the record as the caller passed it, in every trigger of every extension (Stamp empty), also after the table's
//     OnInsert set Stamp in Rec. On Delete(true): the record as Get read it (Stamp T), equal to Rec, in every trigger.
//   - Empty extensions (XOneDeclares) log nothing and change neither the order nor xRec of the one that declares.
// Not measured: OnBeforeDelete, OnModify and OnRename; extensions of Microsoft apps on the table; Insert/Delete without triggers;
//   a Rec change in an earlier extension's trigger; other caller sites (codeunit, subscriber, page).
// BC versions: 27, 28, 29

codeunit 52580 "LT XTO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XTO Log";

    [Test]
    procedure TwoApps_Insert_True()
    var
        R: Record "XA XTO TwoApps";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        Log.Reset();
        R.Insert(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('order', 'D1.BI D2.BI C1.BI C2.BI T.I D1.AI D2.AI C1.AI C2.AI');
        Observer.Expect('r', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure TwoApps_Delete_True()
    var
        R: Record "XA XTO TwoApps";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(1);
        R.Delete(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '5');
        Observer.Expect('order', 'T.D D1.AD D2.AD C1.AD C2.AD');
        Observer.Expect('r', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeApps_Insert_True()
    var
        R: Record "XA XTO ThreeApps";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        Log.Reset();
        R.Insert(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('order', 'B1.BI B2.BI D1.BI D2.BI C1.BI C2.BI T.I B1.AI B2.AI D1.AI D2.AI C1.AI C2.AI');
        Observer.Expect('r', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeApps_Delete_True()
    var
        R: Record "XA XTO ThreeApps";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(1);
        R.Delete(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('order', 'T.D B1.AD B2.AD D1.AD D2.AD C1.AD C2.AD');
        Observer.Expect('r', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeAppsMain_Insert_True()
    var
        R: Record "XA XTO ThreeAppsMain";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        Log.Reset();
        R.Insert(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('order', 'D1.BI D2.BI C1.BI C2.BI M1.BI M2.BI T.I D1.AI D2.AI C1.AI C2.AI M1.AI M2.AI');
        Observer.Expect('r', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeAppsMain_Delete_True()
    var
        R: Record "XA XTO ThreeAppsMain";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(1);
        R.Delete(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('order', 'T.D D1.AD D2.AD C1.AD C2.AD M1.AD M2.AD');
        Observer.Expect('r', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Insert_True()
    var
        R: Record "XA XTO Mixed";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        Log.Reset();
        R.Insert(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('order', 'B1.BI D1.BI D2.BI C1.BI M1.BI M2.BI T.I B1.AI D1.AI D2.AI C1.AI M1.AI M2.AI');
        Observer.Expect('r', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Delete_True()
    var
        R: Record "XA XTO Mixed";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(1);
        R.Delete(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '7');
        Observer.Expect('order', 'T.D B1.AD D1.AD D2.AD C1.AD M1.AD M2.AD');
        Observer.Expect('r', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Verify();
    end;

    [Test]
    procedure OneInMain_Insert_True()
    var
        R: Record "XA XTO OneInMain";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        Log.Reset();
        R.Insert(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('order', 'B1.BI B2.BI D1.BI D2.BI C1.BI C2.BI M1.BI T.I B1.AI B2.AI D1.AI D2.AI C1.AI C2.AI M1.AI');
        Observer.Expect('r', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure OneInMain_Delete_True()
    var
        R: Record "XA XTO OneInMain";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(1);
        R.Delete(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('order', 'T.D B1.AD B2.AD D1.AD D2.AD C1.AD C2.AD M1.AD');
        Observer.Expect('r', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Verify();
    end;

    [Test]
    procedure MsTable_Insert_True()
    var
        R: Record Territory;
        Observer: Codeunit "Probe Observer";
    begin
        R.SetFilter(Code, 'XTO*');
        R.DeleteAll(false);
        R.Reset();
        R.Init();
        R.Code := 'XTO1';
        R.Validate(Name, 'CALLER');
        Log.Reset();
        R.Insert(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '16');
        Observer.Expect('order', 'B1.BI B2.BI D1.BI D2.BI C1.BI C2.BI M1.BI M2.BI B1.AI B2.AI D1.AI D2.AI C1.AI C2.AI M1.AI M2.AI');
        Observer.Expect('r', 'XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER');
        Observer.Expect('x', 'XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure MsTable_Delete_True()
    var
        R: Record Territory;
        Observer: Codeunit "Probe Observer";
    begin
        R.SetFilter(Code, 'XTO*');
        R.DeleteAll(false);
        R.Reset();
        R.Init();
        R.Code := 'XTO1';
        R.Validate(Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get('XTO1');
        R.Delete(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('order', 'B1.AD B2.AD D1.AD D2.AD C1.AD C2.AD M1.AD M2.AD');
        Observer.Expect('r', 'XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER');
        Observer.Expect('x', 'XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER,XTO1|CALLER');
        Observer.Verify();
    end;

    [Test]
    procedure Interleaved_Insert_True()
    var
        R: Record "XA XTO Interleaved";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        Log.Reset();
        R.Insert(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('order', 'B1.BI B2.BI D1.BI D2.BI C1.BI C2.BI M1.BI M2.BI T.I B1.AI B2.AI D1.AI D2.AI C1.AI C2.AI M1.AI M2.AI');
        Observer.Expect('r', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure Interleaved_Delete_True()
    var
        R: Record "XA XTO Interleaved";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(1);
        R.Delete(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('order', 'T.D B1.AD B2.AD D1.AD D2.AD C1.AD C2.AD M1.AD M2.AD');
        Observer.Expect('r', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Verify();
    end;

    [Test]
    procedure ManyPerApp_Insert_True()
    var
        R: Record "XA XTO ManyPerApp";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        Log.Reset();
        R.Insert(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '33');
        Observer.Expect('order', 'B1.BI B2.BI B3.BI B4.BI D1.BI D2.BI D3.BI D4.BI C1.BI C2.BI C3.BI C4.BI M1.BI M2.BI M3.BI M4.BI T.I B1.AI B2.AI B3.AI B4.AI D1.AI D2.AI D3.AI D4.AI C1.AI C2.AI C3.AI C4.AI M1.AI M2.AI M3.AI M4.AI');
        Observer.Expect('r', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure ManyPerApp_Delete_True()
    var
        R: Record "XA XTO ManyPerApp";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(1);
        R.Delete(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('order', 'T.D B1.AD B2.AD B3.AD B4.AD D1.AD D2.AD D3.AD D4.AD C1.AD C2.AD C3.AD C4.AD M1.AD M2.AD M3.AD M4.AD');
        Observer.Expect('r', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Verify();
    end;

    [Test]
    procedure NameRev_Insert_True()
    var
        R: Record "XA XTO NameRev";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        Log.Reset();
        R.Insert(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '17');
        Observer.Expect('order', 'Bb.BI Ba.BI Db.BI Da.BI Cb.BI Ca.BI Mb.BI Ma.BI T.I Bb.AI Ba.AI Db.AI Da.AI Cb.AI Ca.AI Mb.AI Ma.AI');
        Observer.Expect('r', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|,1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure NameRev_Delete_True()
    var
        R: Record "XA XTO NameRev";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(1);
        R.Delete(true);
        ObserveOrder(Observer);
        Observer.Expect('lines', '9');
        Observer.Expect('order', 'T.D Bb.AD Ba.AD Db.AD Da.AD Cb.AD Ca.AD Mb.AD Ma.AD');
        Observer.Expect('r', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Expect('x', '1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T,1|CALLER|T');
        Observer.Verify();
    end;

    [Test]
    procedure XOneEach_Insert_True()
    var
        R: Record "XA XTO XOneEach";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        Log.Reset();
        R.Insert(true);
        ObserveLines(Observer);
        Observer.Expect('lines', '11');
        Observer.Expect('l1', 'B1.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l2', 'D1.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l3', 'C1.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l4', 'M1.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l5', 'M2.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l6', 'T.I r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l7', 'B1.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l8', 'D1.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l9', 'C1.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l10', 'M1.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l11', 'M2.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure XOneEach_Delete_True()
    var
        R: Record "XA XTO XOneEach";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(1);
        R.Delete(true);
        ObserveLines(Observer);
        Observer.Expect('lines', '6');
        Observer.Expect('l1', 'T.D r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l2', 'B1.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l3', 'D1.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l4', 'C1.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l5', 'M1.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l6', 'M2.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Verify();
    end;

    [Test]
    procedure XMixed_Insert_True()
    var
        R: Record "XA XTO XMixed";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        Log.Reset();
        R.Insert(true);
        ObserveLines(Observer);
        Observer.Expect('lines', '15');
        Observer.Expect('l1', 'B1.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l2', 'D1.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l3', 'D2.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l4', 'C1.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l5', 'M1.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l6', 'M2.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l7', 'M3.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l8', 'T.I r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l9', 'B1.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l10', 'D1.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l11', 'D2.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l12', 'C1.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l13', 'M1.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l14', 'M2.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l15', 'M3.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure XMixed_Delete_True()
    var
        R: Record "XA XTO XMixed";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(1);
        R.Delete(true);
        ObserveLines(Observer);
        Observer.Expect('lines', '8');
        Observer.Expect('l1', 'T.D r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l2', 'B1.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l3', 'D1.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l4', 'D2.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l5', 'C1.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l6', 'M1.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l7', 'M2.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l8', 'M3.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Verify();
    end;

    [Test]
    procedure XOneDeclares_Insert_True()
    var
        R: Record "XA XTO XOneDeclares";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        Log.Reset();
        R.Insert(true);
        ObserveLines(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'T.I r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l2', 'M1.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure XOneDeclares_Delete_True()
    var
        R: Record "XA XTO XOneDeclares";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(1);
        R.Delete(true);
        ObserveLines(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('l1', 'T.D r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l2', 'M1.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Verify();
    end;

    [Test]
    procedure XOnePerAppOnInsert_Insert_True()
    var
        R: Record "XA XTO XOnePerAppOnInsert";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        Log.Reset();
        R.Insert(true);
        ObserveLines(Observer);
        Observer.Expect('lines', '21');
        Observer.Expect('l1', 'B1.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l2', 'B2.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l3', 'D1.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l4', 'D2.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l5', 'C1.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l6', 'C2.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l7', 'M1.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l8', 'M2.BI r=1|CALLER| x=1|CALLER|');
        Observer.Expect('l9', 'T.I r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l10', 'B1.I r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l11', 'D1.I r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l12', 'C1.I r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l13', 'M1.I r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l14', 'B1.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l15', 'B2.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l16', 'D1.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l17', 'D2.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l18', 'C1.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l19', 'C2.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l20', 'M1.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Expect('l21', 'M2.AI r=1|CALLER|T x=1|CALLER|');
        Observer.Verify();
    end;

    [Test]
    procedure XOnePerAppOnInsert_Delete_True()
    var
        R: Record "XA XTO XOnePerAppOnInsert";
        Observer: Codeunit "Probe Observer";
    begin
        R.DeleteAll(false);
        R.Init();
        R."Entry No." := 1;
        R.Validate(Name, 'CALLER');
        R.Insert(true);
        Log.Reset();
        Clear(R);
        R.Get(1);
        R.Delete(true);
        ObserveLines(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'T.D r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l2', 'B1.D r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l3', 'D1.D r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l4', 'C1.D r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l5', 'M1.D r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l6', 'B1.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l7', 'B2.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l8', 'D1.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l9', 'D2.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l10', 'C1.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l11', 'C2.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l12', 'M1.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Expect('l13', 'M2.AD r=1|CALLER|T x=1|CALLER|T');
        Observer.Verify();
    end;

    local procedure ObserveOrder(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('lines', Format(Log.Count()));
        Observer.Observe('order', Log.Order());
        Observer.Observe('r', Log.RecTexts());
        Observer.Observe('x', Log.XRecTexts());
    end;

    local procedure ObserveLines(var Observer: Codeunit "Probe Observer")
    var
        Index: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for Index := 1 to Log.Count() do
            Observer.Observe('l' + Format(Index), Log.Line(Index));
    end;
}
