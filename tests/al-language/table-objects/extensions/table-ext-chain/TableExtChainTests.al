// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); XApp A tables 99151 to 99163 and the log, extensions of XApp A, B, C, D and the main app (TcoXaObjects.al, TcoXbExts.al, TcoXcExts.al, TcoXdExts.al, TableExtChainMExts.al); test codeunit 62301.
// Probe (al-runner pull request 10793, assumption table-ext-same-dependency-app): the order of the triggers of table extensions in many apps.
// The table "LT TCO T<cell>" of XApp A has one extension in each of the apps named for the cell (the tag of an extension's log entry is
// its app: A, B, C, D, M the main app, O the OnPrem test app). Each extension logs its OnBefore/On/OnAfter triggers of Insert, Modify,
// Rename and Delete (every extension declares all of them, with a statement in each) into the log "LT TCO Log" of XApp A. The apps depend
// on one another as XApp B on A; XApp D on A; XApp C on B, A and D; the main app on A, B and C; the OnPrem test app on the main app and A;
// so a cell with B, D and C holds a diamond (B and D are independent of each other, C depends on both). The object ids of the extensions
// fall from A (highest) to M and O, against the order of the apps. A test records, for Insert(true), Modify(true), Rename, Delete(true) and
// DeleteAll(true), the apps in the order their triggers ran.
// Cells M1 to M6: the test runs in the main app (Cloud job); the OnPrem test app is not installed.
// Every test records what BC produced with Observer.Expect and ends in Verify().
// BC versions: 27, 28, 29

codeunit 62301 "LT TCO M Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Cell_M1()
    var
        Row: Record "LT TCO TM1";
        Log: Codeunit "LT TCO Log";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Log.Take();
        Row.Init();
        Row."Entry No." := 1;
        Row.Name := 'a';
        Row.Insert(true);
        Observer.Observe('insert', Log.Take());
        Row.Name := 'b';
        Row.Modify(true);
        Observer.Observe('modify', Log.Take());
        Row.Rename(2);
        Observer.Observe('rename', Log.Take());
        Row.Delete(true);
        Observer.Observe('delete', Log.Take());
        Row.Init();
        Row."Entry No." := 3;
        Row.Insert();
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('deleteall', Log.Take());
        Observer.Expect('insert', 'A.BI B.BI C.BI M.BI A.I B.I C.I M.I A.AI B.AI C.AI M.AI');
        Observer.Expect('modify', 'A.BM B.BM C.BM M.BM A.M B.M C.M M.M A.AM B.AM C.AM M.AM');
        Observer.Expect('rename', 'A.BR B.BR C.BR M.BR A.R B.R C.R M.R A.AR B.AR C.AR M.AR');
        Observer.Expect('delete', 'A.BD B.BD C.BD M.BD A.D B.D C.D M.D A.AD B.AD C.AD M.AD');
        Observer.Expect('deleteall', 'A.BD B.BD C.BD M.BD A.D B.D C.D M.D A.AD B.AD C.AD M.AD');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M2()
    var
        Row: Record "LT TCO TM2";
        Log: Codeunit "LT TCO Log";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Log.Take();
        Row.Init();
        Row."Entry No." := 1;
        Row.Name := 'a';
        Row.Insert(true);
        Observer.Observe('insert', Log.Take());
        Row.Name := 'b';
        Row.Modify(true);
        Observer.Observe('modify', Log.Take());
        Row.Rename(2);
        Observer.Observe('rename', Log.Take());
        Row.Delete(true);
        Observer.Observe('delete', Log.Take());
        Row.Init();
        Row."Entry No." := 3;
        Row.Insert();
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('deleteall', Log.Take());
        Observer.Expect('insert', 'B.BI C.BI M.BI B.I C.I M.I B.AI C.AI M.AI');
        Observer.Expect('modify', 'B.BM C.BM M.BM B.M C.M M.M B.AM C.AM M.AM');
        Observer.Expect('rename', 'B.BR C.BR M.BR B.R C.R M.R B.AR C.AR M.AR');
        Observer.Expect('delete', 'B.BD C.BD M.BD B.D C.D M.D B.AD C.AD M.AD');
        Observer.Expect('deleteall', 'B.BD C.BD M.BD B.D C.D M.D B.AD C.AD M.AD');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M3()
    var
        Row: Record "LT TCO TM3";
        Log: Codeunit "LT TCO Log";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Log.Take();
        Row.Init();
        Row."Entry No." := 1;
        Row.Name := 'a';
        Row.Insert(true);
        Observer.Observe('insert', Log.Take());
        Row.Name := 'b';
        Row.Modify(true);
        Observer.Observe('modify', Log.Take());
        Row.Rename(2);
        Observer.Observe('rename', Log.Take());
        Row.Delete(true);
        Observer.Observe('delete', Log.Take());
        Row.Init();
        Row."Entry No." := 3;
        Row.Insert();
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('deleteall', Log.Take());
        Observer.Expect('insert', 'A.BI B.BI D.BI C.BI M.BI A.I B.I D.I C.I M.I A.AI B.AI D.AI C.AI M.AI');
        Observer.Expect('modify', 'A.BM B.BM D.BM C.BM M.BM A.M B.M D.M C.M M.M A.AM B.AM D.AM C.AM M.AM');
        Observer.Expect('rename', 'A.BR B.BR D.BR C.BR M.BR A.R B.R D.R C.R M.R A.AR B.AR D.AR C.AR M.AR');
        Observer.Expect('delete', 'A.BD B.BD D.BD C.BD M.BD A.D B.D D.D C.D M.D A.AD B.AD D.AD C.AD M.AD');
        Observer.Expect('deleteall', 'A.BD B.BD D.BD C.BD M.BD A.D B.D D.D C.D M.D A.AD B.AD D.AD C.AD M.AD');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M4()
    var
        Row: Record "LT TCO TM4";
        Log: Codeunit "LT TCO Log";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Log.Take();
        Row.Init();
        Row."Entry No." := 1;
        Row.Name := 'a';
        Row.Insert(true);
        Observer.Observe('insert', Log.Take());
        Row.Name := 'b';
        Row.Modify(true);
        Observer.Observe('modify', Log.Take());
        Row.Rename(2);
        Observer.Observe('rename', Log.Take());
        Row.Delete(true);
        Observer.Observe('delete', Log.Take());
        Row.Init();
        Row."Entry No." := 3;
        Row.Insert();
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('deleteall', Log.Take());
        Observer.Expect('insert', 'A.BI B.BI D.BI C.BI A.I B.I D.I C.I A.AI B.AI D.AI C.AI');
        Observer.Expect('modify', 'A.BM B.BM D.BM C.BM A.M B.M D.M C.M A.AM B.AM D.AM C.AM');
        Observer.Expect('rename', 'A.BR B.BR D.BR C.BR A.R B.R D.R C.R A.AR B.AR D.AR C.AR');
        Observer.Expect('delete', 'A.BD B.BD D.BD C.BD A.D B.D D.D C.D A.AD B.AD D.AD C.AD');
        Observer.Expect('deleteall', 'A.BD B.BD D.BD C.BD A.D B.D D.D C.D A.AD B.AD D.AD C.AD');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M5()
    var
        Row: Record "LT TCO TM5";
        Log: Codeunit "LT TCO Log";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Log.Take();
        Row.Init();
        Row."Entry No." := 1;
        Row.Name := 'a';
        Row.Insert(true);
        Observer.Observe('insert', Log.Take());
        Row.Name := 'b';
        Row.Modify(true);
        Observer.Observe('modify', Log.Take());
        Row.Rename(2);
        Observer.Observe('rename', Log.Take());
        Row.Delete(true);
        Observer.Observe('delete', Log.Take());
        Row.Init();
        Row."Entry No." := 3;
        Row.Insert();
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('deleteall', Log.Take());
        Observer.Expect('insert', 'A.BI B.BI D.BI M.BI A.I B.I D.I M.I A.AI B.AI D.AI M.AI');
        Observer.Expect('modify', 'A.BM B.BM D.BM M.BM A.M B.M D.M M.M A.AM B.AM D.AM M.AM');
        Observer.Expect('rename', 'A.BR B.BR D.BR M.BR A.R B.R D.R M.R A.AR B.AR D.AR M.AR');
        Observer.Expect('delete', 'A.BD B.BD D.BD M.BD A.D B.D D.D M.D A.AD B.AD D.AD M.AD');
        Observer.Expect('deleteall', 'A.BD B.BD D.BD M.BD A.D B.D D.D M.D A.AD B.AD D.AD M.AD');
        Observer.Verify();
    end;

    [Test]
    procedure Cell_M6()
    var
        Row: Record "LT TCO TM6";
        Log: Codeunit "LT TCO Log";
        Observer: Codeunit "Probe Observer";
    begin
        Row.DeleteAll();
        Log.Take();
        Row.Init();
        Row."Entry No." := 1;
        Row.Name := 'a';
        Row.Insert(true);
        Observer.Observe('insert', Log.Take());
        Row.Name := 'b';
        Row.Modify(true);
        Observer.Observe('modify', Log.Take());
        Row.Rename(2);
        Observer.Observe('rename', Log.Take());
        Row.Delete(true);
        Observer.Observe('delete', Log.Take());
        Row.Init();
        Row."Entry No." := 3;
        Row.Insert();
        Log.Take();
        Row.DeleteAll(true);
        Observer.Observe('deleteall', Log.Take());
        Observer.Expect('insert', 'A.BI B.BI C.BI A.I B.I C.I A.AI B.AI C.AI');
        Observer.Expect('modify', 'A.BM B.BM C.BM A.M B.M C.M A.AM B.AM C.AM');
        Observer.Expect('rename', 'A.BR B.BR C.BR A.R B.R C.R A.AR B.AR C.AR');
        Observer.Expect('delete', 'A.BD B.BD C.BD A.D B.D C.D A.AD B.AD C.AD');
        Observer.Expect('deleteall', 'A.BD B.BD C.BD A.D B.D C.D A.AD B.AD C.AD');
        Observer.Verify();
    end;
}
