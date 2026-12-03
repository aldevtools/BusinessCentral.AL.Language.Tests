// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); XApp A objects 56300..56305 and 50310 (XA XWO Wide, XA XWO Pair, XA XWO Log and A's own
//   extensions), extensions 56306 (XApp B), 56307 (XApp C), 56308..56309 (XApp D), 56310 (XApp M), 56311 (XApp F), and this app's
//   56312..56313 (XRecXwoOrderObjects.al)
// local object: the table and table extension triggers of seven apps are what is under test.
// Probe (al-runner pull request 10203, review round 1; al-runner issue 6924): the order in which Insert(true), Modify(true),
//   Rename and Delete(true) run the triggers of a table that is extended by its own app and by six other apps ("XA XWO Wide"), and
//   of a table extended twice by its own app, by an app the test app does not depend on and by the test app ("XA XWO Pair").
//   Every trigger logs its app, its kind, xRec and Rec. Already pinned, not repeated: six apps without the table's own app
//   (XRecMsMultiAppsTests.al, Insert_True_XAOrder_SixApps and Delete_True_XAOrder_SixApps).
// Facts (the same on 27.5, 28.5 and 29.0):
//   - Wide: OnBefore<X> of A, M, B, D, C, this app, F; then the table's own On<X>; then On<X> and OnAfter<X> in the same app order.
//     The table's own app (A) comes first; C, which declares only insert and modify triggers, is skipped for Rename and Delete;
//   - Pair: the two extensions of A run in object id order (56304 "XA XWO Pair Z" before 56305 "XA XWO Pair A"), then D, then this
//     app, for every trigger kind;
//   - xRec equals Rec in every insert, modify and delete trigger called from code; in every rename trigger xRec has the old key.

codeunit 50311 "LT XWO Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "XA XWO Log";

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe('l' + Format(i), Log.Line(i));
    end;

    local procedure SeedWide()
    var
        Row: Record "XA XWO Wide";
    begin
        Row."Entry No." := 1;
        Row.Name := 'OLD';
        Row.Insert(false);
    end;

    local procedure SeedPair()
    var
        Row: Record "XA XWO Pair";
    begin
        Row."Entry No." := 1;
        Row.Name := 'OLD';
        Row.Insert(false);
    end;

    [Test]
    procedure Wide_Insert_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Wide";
    begin
        Row.DeleteAll();
        Log.Reset();
        Row.Init();
        Row."Entry No." := 1;
        Row.Name := 'N';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'A.BI x=1/N r=1/N');
        Observer.Expect('l2', 'M.BI x=1/N r=1/N');
        Observer.Expect('l3', 'B.BI x=1/N r=1/N');
        Observer.Expect('l4', 'D.BI x=1/N r=1/N');
        Observer.Expect('l5', 'C.BI x=1/N r=1/N');
        Observer.Expect('l6', 'L.BI x=1/N r=1/N');
        Observer.Expect('l7', 'F.BI x=1/N r=1/N');
        Observer.Expect('l8', 'T.I x=1/N r=1/N');
        Observer.Expect('l9', 'A.I x=1/N r=1/N');
        Observer.Expect('l10', 'M.I x=1/N r=1/N');
        Observer.Expect('l11', 'B.I x=1/N r=1/N');
        Observer.Expect('l12', 'D.I x=1/N r=1/N');
        Observer.Expect('l13', 'C.I x=1/N r=1/N');
        Observer.Expect('l14', 'L.I x=1/N r=1/N');
        Observer.Expect('l15', 'F.I x=1/N r=1/N');
        Observer.Expect('l16', 'A.AI x=1/N r=1/N');
        Observer.Expect('l17', 'M.AI x=1/N r=1/N');
        Observer.Expect('l18', 'B.AI x=1/N r=1/N');
        Observer.Expect('l19', 'D.AI x=1/N r=1/N');
        Observer.Expect('l20', 'C.AI x=1/N r=1/N');
        Observer.Expect('l21', 'L.AI x=1/N r=1/N');
        Observer.Expect('l22', 'F.AI x=1/N r=1/N');
        Observer.Verify();
    end;

    [Test]
    procedure Wide_Modify_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Wide";
    begin
        Row.DeleteAll();
        SeedWide();
        Log.Reset();
        Row.Get(1);
        Row.Name := 'NEW';
        Row.Modify(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '22');
        Observer.Expect('l1', 'A.BM x=1/NEW r=1/NEW');
        Observer.Expect('l2', 'M.BM x=1/NEW r=1/NEW');
        Observer.Expect('l3', 'B.BM x=1/NEW r=1/NEW');
        Observer.Expect('l4', 'D.BM x=1/NEW r=1/NEW');
        Observer.Expect('l5', 'C.BM x=1/NEW r=1/NEW');
        Observer.Expect('l6', 'L.BM x=1/NEW r=1/NEW');
        Observer.Expect('l7', 'F.BM x=1/NEW r=1/NEW');
        Observer.Expect('l8', 'T.M x=1/NEW r=1/NEW');
        Observer.Expect('l9', 'A.M x=1/NEW r=1/NEW');
        Observer.Expect('l10', 'M.M x=1/NEW r=1/NEW');
        Observer.Expect('l11', 'B.M x=1/NEW r=1/NEW');
        Observer.Expect('l12', 'D.M x=1/NEW r=1/NEW');
        Observer.Expect('l13', 'C.M x=1/NEW r=1/NEW');
        Observer.Expect('l14', 'L.M x=1/NEW r=1/NEW');
        Observer.Expect('l15', 'F.M x=1/NEW r=1/NEW');
        Observer.Expect('l16', 'A.AM x=1/NEW r=1/NEW');
        Observer.Expect('l17', 'M.AM x=1/NEW r=1/NEW');
        Observer.Expect('l18', 'B.AM x=1/NEW r=1/NEW');
        Observer.Expect('l19', 'D.AM x=1/NEW r=1/NEW');
        Observer.Expect('l20', 'C.AM x=1/NEW r=1/NEW');
        Observer.Expect('l21', 'L.AM x=1/NEW r=1/NEW');
        Observer.Expect('l22', 'F.AM x=1/NEW r=1/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure Wide_Rename_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Wide";
    begin
        Row.DeleteAll();
        SeedWide();
        Log.Reset();
        Row.Get(1);
        Row.Name := 'MID';
        Row.Rename(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '19');
        Observer.Expect('l1', 'A.BR x=1/MID r=2/MID');
        Observer.Expect('l2', 'M.BR x=1/MID r=2/MID');
        Observer.Expect('l3', 'B.BR x=1/MID r=2/MID');
        Observer.Expect('l4', 'D.BR x=1/MID r=2/MID');
        Observer.Expect('l5', 'L.BR x=1/MID r=2/MID');
        Observer.Expect('l6', 'F.BR x=1/MID r=2/MID');
        Observer.Expect('l7', 'T.R x=1/MID r=2/MID');
        Observer.Expect('l8', 'A.R x=1/MID r=2/MID');
        Observer.Expect('l9', 'M.R x=1/MID r=2/MID');
        Observer.Expect('l10', 'B.R x=1/MID r=2/MID');
        Observer.Expect('l11', 'D.R x=1/MID r=2/MID');
        Observer.Expect('l12', 'L.R x=1/MID r=2/MID');
        Observer.Expect('l13', 'F.R x=1/MID r=2/MID');
        Observer.Expect('l14', 'A.AR x=1/MID r=2/MID');
        Observer.Expect('l15', 'M.AR x=1/MID r=2/MID');
        Observer.Expect('l16', 'B.AR x=1/MID r=2/MID');
        Observer.Expect('l17', 'D.AR x=1/MID r=2/MID');
        Observer.Expect('l18', 'L.AR x=1/MID r=2/MID');
        Observer.Expect('l19', 'F.AR x=1/MID r=2/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Wide_Delete_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Wide";
    begin
        Row.DeleteAll();
        SeedWide();
        Log.Reset();
        Row.Get(1);
        Row.Name := 'DEL';
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '19');
        Observer.Expect('l1', 'A.BD x=1/DEL r=1/DEL');
        Observer.Expect('l2', 'M.BD x=1/DEL r=1/DEL');
        Observer.Expect('l3', 'B.BD x=1/DEL r=1/DEL');
        Observer.Expect('l4', 'D.BD x=1/DEL r=1/DEL');
        Observer.Expect('l5', 'L.BD x=1/DEL r=1/DEL');
        Observer.Expect('l6', 'F.BD x=1/DEL r=1/DEL');
        Observer.Expect('l7', 'T.D x=1/DEL r=1/DEL');
        Observer.Expect('l8', 'A.D x=1/DEL r=1/DEL');
        Observer.Expect('l9', 'M.D x=1/DEL r=1/DEL');
        Observer.Expect('l10', 'B.D x=1/DEL r=1/DEL');
        Observer.Expect('l11', 'D.D x=1/DEL r=1/DEL');
        Observer.Expect('l12', 'L.D x=1/DEL r=1/DEL');
        Observer.Expect('l13', 'F.D x=1/DEL r=1/DEL');
        Observer.Expect('l14', 'A.AD x=1/DEL r=1/DEL');
        Observer.Expect('l15', 'M.AD x=1/DEL r=1/DEL');
        Observer.Expect('l16', 'B.AD x=1/DEL r=1/DEL');
        Observer.Expect('l17', 'D.AD x=1/DEL r=1/DEL');
        Observer.Expect('l18', 'L.AD x=1/DEL r=1/DEL');
        Observer.Expect('l19', 'F.AD x=1/DEL r=1/DEL');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_Insert_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Pair";
    begin
        Row.DeleteAll();
        Log.Reset();
        Row.Init();
        Row."Entry No." := 1;
        Row.Name := 'N';
        Row.Insert(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'A2.BI x=1/N r=1/N');
        Observer.Expect('l2', 'A1.BI x=1/N r=1/N');
        Observer.Expect('l3', 'D.BI x=1/N r=1/N');
        Observer.Expect('l4', 'L.BI x=1/N r=1/N');
        Observer.Expect('l5', 'T.I x=1/N r=1/N');
        Observer.Expect('l6', 'A2.I x=1/N r=1/N');
        Observer.Expect('l7', 'A1.I x=1/N r=1/N');
        Observer.Expect('l8', 'D.I x=1/N r=1/N');
        Observer.Expect('l9', 'L.I x=1/N r=1/N');
        Observer.Expect('l10', 'A2.AI x=1/N r=1/N');
        Observer.Expect('l11', 'A1.AI x=1/N r=1/N');
        Observer.Expect('l12', 'D.AI x=1/N r=1/N');
        Observer.Expect('l13', 'L.AI x=1/N r=1/N');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_Modify_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Pair";
    begin
        Row.DeleteAll();
        SeedPair();
        Log.Reset();
        Row.Get(1);
        Row.Name := 'NEW';
        Row.Modify(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'A2.BM x=1/NEW r=1/NEW');
        Observer.Expect('l2', 'A1.BM x=1/NEW r=1/NEW');
        Observer.Expect('l3', 'D.BM x=1/NEW r=1/NEW');
        Observer.Expect('l4', 'L.BM x=1/NEW r=1/NEW');
        Observer.Expect('l5', 'T.M x=1/NEW r=1/NEW');
        Observer.Expect('l6', 'A2.M x=1/NEW r=1/NEW');
        Observer.Expect('l7', 'A1.M x=1/NEW r=1/NEW');
        Observer.Expect('l8', 'D.M x=1/NEW r=1/NEW');
        Observer.Expect('l9', 'L.M x=1/NEW r=1/NEW');
        Observer.Expect('l10', 'A2.AM x=1/NEW r=1/NEW');
        Observer.Expect('l11', 'A1.AM x=1/NEW r=1/NEW');
        Observer.Expect('l12', 'D.AM x=1/NEW r=1/NEW');
        Observer.Expect('l13', 'L.AM x=1/NEW r=1/NEW');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_Rename_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Pair";
    begin
        Row.DeleteAll();
        SeedPair();
        Log.Reset();
        Row.Get(1);
        Row.Name := 'MID';
        Row.Rename(2);
        ObserveLog(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'A2.BR x=1/MID r=2/MID');
        Observer.Expect('l2', 'A1.BR x=1/MID r=2/MID');
        Observer.Expect('l3', 'D.BR x=1/MID r=2/MID');
        Observer.Expect('l4', 'L.BR x=1/MID r=2/MID');
        Observer.Expect('l5', 'T.R x=1/MID r=2/MID');
        Observer.Expect('l6', 'A2.R x=1/MID r=2/MID');
        Observer.Expect('l7', 'A1.R x=1/MID r=2/MID');
        Observer.Expect('l8', 'D.R x=1/MID r=2/MID');
        Observer.Expect('l9', 'L.R x=1/MID r=2/MID');
        Observer.Expect('l10', 'A2.AR x=1/MID r=2/MID');
        Observer.Expect('l11', 'A1.AR x=1/MID r=2/MID');
        Observer.Expect('l12', 'D.AR x=1/MID r=2/MID');
        Observer.Expect('l13', 'L.AR x=1/MID r=2/MID');
        Observer.Verify();
    end;

    [Test]
    procedure Pair_Delete_Order()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "XA XWO Pair";
    begin
        Row.DeleteAll();
        SeedPair();
        Log.Reset();
        Row.Get(1);
        Row.Name := 'DEL';
        Row.Delete(true);
        ObserveLog(Observer);
        Observer.Expect('lines', '13');
        Observer.Expect('l1', 'A2.BD x=1/DEL r=1/DEL');
        Observer.Expect('l2', 'A1.BD x=1/DEL r=1/DEL');
        Observer.Expect('l3', 'D.BD x=1/DEL r=1/DEL');
        Observer.Expect('l4', 'L.BD x=1/DEL r=1/DEL');
        Observer.Expect('l5', 'T.D x=1/DEL r=1/DEL');
        Observer.Expect('l6', 'A2.D x=1/DEL r=1/DEL');
        Observer.Expect('l7', 'A1.D x=1/DEL r=1/DEL');
        Observer.Expect('l8', 'D.D x=1/DEL r=1/DEL');
        Observer.Expect('l9', 'L.D x=1/DEL r=1/DEL');
        Observer.Expect('l10', 'A2.AD x=1/DEL r=1/DEL');
        Observer.Expect('l11', 'A1.AD x=1/DEL r=1/DEL');
        Observer.Expect('l12', 'D.AD x=1/DEL r=1/DEL');
        Observer.Expect('l13', 'L.AD x=1/DEL r=1/DEL');
        Observer.Verify();
    end;
}
