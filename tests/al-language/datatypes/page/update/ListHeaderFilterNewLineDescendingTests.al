// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// A List whose SourceTableView sorts descending: after a header filter it stands on the new, empty line at every measured row
//   count, 1 to 41, so the 39/40 boundary of the ascending List does not apply; First then goes to the highest number.
//   Fixtures: ListHeaderFilterNewLineBoundaryObjects.al.
// Each test: OpenEdit on a view without rows, then the steps of its name: header filter 1 (SecondFilter: filter 2 first, a view of
//   3 rows), First and Next, after the action MNone for Action; or OK.
//   Observed after each step: NoCtl/NoteCtl:triggers that ran (R, C = OnAfterGetRecord, OnAfterGetCurrRecord, W1_K003 =
//   OnNewRecord with BelowxRec true and xRec = K003, the last row of the view, A/a = start/end of the action, R1-20 = rows 1 to 20 in turn); db = row
//   count;stored rows No/Batch/Note/Kind. OnNewRecord sets Note = 'new', so "/new" is the new line.
// Measured on BC 28.5, two runs with equal results.
// BC versions: 27-29

codeunit 80130 "NLA Descending Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NLA Log";

    local procedure Initialize()
    var
        NlaRow: Record "NLA Row";
    begin
        NlaRow.DeleteAll();
        Log.Start();
        Observer.Discard();
    end;

    [Test]
    procedure d_DM_1_First()
    // CLAIM: page DM, 1 row in the view of filter 1; OpenEdit on a view without rows, then 1, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2First', 'true,K001/:R1;R1;C1;');
        Observer.Expect('3Next', 'true,/new:W1_K001;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_3_First()
    // CLAIM: page DM, 3 rows in the view of filter 1; OpenEdit on a view without rows, then 1, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-3;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2First', 'true,K003/:R3;R3;C3;');
        Observer.Expect('3Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_19_First()
    // CLAIM: page DM, 19 rows in the view of filter 1; OpenEdit on a view without rows, then 1, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 19);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-19;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2First', 'true,K019/:R19;R19;C19;');
        Observer.Expect('3Next', 'true,K018/:R18;R18;C18;');
        Observer.Expect('end', '');
        Observer.Expect('db', '19');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_20_First()
    // CLAIM: page DM, 20 rows in the view of filter 1; OpenEdit on a view without rows, then 1, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-20;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2First', 'true,K020/:R20;R20;C20;');
        Observer.Expect('3Next', 'true,K019/:R19;R19;C19;');
        Observer.Expect('end', '');
        Observer.Expect('db', '20');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_21_First()
    // CLAIM: page DM, 21 rows in the view of filter 1; OpenEdit on a view without rows, then 1, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-21;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2First', 'true,K021/:R21;R21;C21;');
        Observer.Expect('3Next', 'true,K020/:R20;R20;C20;');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_1_Action()
    // CLAIM: page DM, 1 row in the view of filter 1; OpenEdit on a view without rows, then 1, action MNone, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MNone.Invoke();
        Observer.Observe('2MNone', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2MNone', '/new:R_/new;A_/new;a_/new;R1;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('3First', 'true,K001/:R1;R1;C1;');
        Observer.Expect('4Next', 'true,/new:W1_K001;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_3_Action()
    // CLAIM: page DM, 3 rows in the view of filter 1; OpenEdit on a view without rows, then 1, action MNone, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MNone.Invoke();
        Observer.Observe('2MNone', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-3;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2MNone', '/new:R_/new;A_/new;a_/new;R1;R1-3;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('3First', 'true,K003/:R3;R3;C3;');
        Observer.Expect('4Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_19_Action()
    // CLAIM: page DM, 19 rows in the view of filter 1; OpenEdit on a view without rows, then 1, action MNone, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 19);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MNone.Invoke();
        Observer.Observe('2MNone', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-19;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2MNone', '/new:R_/new;A_/new;a_/new;R1;R1-19;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('3First', 'true,K019/:R19;R19;C19;');
        Observer.Expect('4Next', 'true,K018/:R18;R18;C18;');
        Observer.Expect('end', '');
        Observer.Expect('db', '19');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_20_Action()
    // CLAIM: page DM, 20 rows in the view of filter 1; OpenEdit on a view without rows, then 1, action MNone, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MNone.Invoke();
        Observer.Observe('2MNone', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-20;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2MNone', '/new:R_/new;A_/new;a_/new;R1;R1-20;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('3First', 'true,K020/:R20;R20;C20;');
        Observer.Expect('4Next', 'true,K019/:R19;R19;C19;');
        Observer.Expect('end', '');
        Observer.Expect('db', '20');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_21_Action()
    // CLAIM: page DM, 21 rows in the view of filter 1; OpenEdit on a view without rows, then 1, action MNone, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MNone.Invoke();
        Observer.Observe('2MNone', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-21;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2MNone', '/new:R_/new;A_/new;a_/new;R1;R1-21;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('3First', 'true,K021/:R21;R21;C21;');
        Observer.Expect('4Next', 'true,K020/:R20;R20;C20;');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_1_OK()
    // CLAIM: page DM, 1 row in the view of filter 1; OpenEdit on a view without rows, then 1, OK.
    var
        P: TestPage "NLA DM";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('2OK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2OK', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_3_OK()
    // CLAIM: page DM, 3 rows in the view of filter 1; OpenEdit on a view without rows, then 1, OK.
    var
        P: TestPage "NLA DM";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('2OK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-3;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2OK', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_19_OK()
    // CLAIM: page DM, 19 rows in the view of filter 1; OpenEdit on a view without rows, then 1, OK.
    var
        P: TestPage "NLA DM";
    begin
        Initialize();
        Log.Rows(1, 1, 19);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('2OK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-19;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2OK', '');
        Observer.Expect('db', '19');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_20_OK()
    // CLAIM: page DM, 20 rows in the view of filter 1; OpenEdit on a view without rows, then 1, OK.
    var
        P: TestPage "NLA DM";
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('2OK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-20;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2OK', '');
        Observer.Expect('db', '20');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_21_OK()
    // CLAIM: page DM, 21 rows in the view of filter 1; OpenEdit on a view without rows, then 1, OK.
    var
        P: TestPage "NLA DM";
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('2OK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-21;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2OK', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_1_SecondFilter()
    // CLAIM: page DM, 1 row in the view of filter 1, 3 rows in the view of filter 2; OpenEdit on a view without rows, then 2, 1, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1f2', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f2', '/new:V;v;R201-203;R201;R201;C201;W1_K201;C_/new;');
        Observer.Expect('2f1', '/new:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('3First', 'true,K001/:R1;R1;C1;');
        Observer.Expect('4Next', 'true,/new:W1_K001;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_3_SecondFilter()
    // CLAIM: page DM, 3 rows in the view of filter 1, 3 rows in the view of filter 2; OpenEdit on a view without rows, then 2, 1, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1f2', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f2', '/new:V;v;R201-203;R201;R201;C201;W1_K201;C_/new;');
        Observer.Expect('2f1', '/new:V;v;R1-3;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('3First', 'true,K003/:R3;R3;C3;');
        Observer.Expect('4Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '6');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_20_SecondFilter()
    // CLAIM: page DM, 20 rows in the view of filter 1, 3 rows in the view of filter 2; OpenEdit on a view without rows, then 2, 1, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1f2', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f2', '/new:V;v;R201-203;R201;R201;C201;W1_K201;C_/new;');
        Observer.Expect('2f1', '/new:V;v;R1-20;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('3First', 'true,K020/:R20;R20;C20;');
        Observer.Expect('4Next', 'true,K019/:R19;R19;C19;');
        Observer.Expect('end', '');
        Observer.Expect('db', '23');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_21_SecondFilter()
    // CLAIM: page DM, 21 rows in the view of filter 1, 3 rows in the view of filter 2; OpenEdit on a view without rows, then 2, 1, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1f2', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f2', '/new:V;v;R201-203;R201;R201;C201;W1_K201;C_/new;');
        Observer.Expect('2f1', '/new:V;v;R1-21;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('3First', 'true,K021/:R21;R21;C21;');
        Observer.Expect('4Next', 'true,K020/:R20;R20;C20;');
        Observer.Expect('end', '');
        Observer.Expect('db', '24');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_40_First()
    // CLAIM: page DM, 40 rows in the view of filter 1; OpenEdit on a view without rows, then 1, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-21;R1;R21-40;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2First', 'true,K040/:R40;R40;C40;');
        Observer.Expect('3Next', 'true,K039/:R39;R39;C39;');
        Observer.Expect('end', '');
        Observer.Expect('db', '40');
        Observer.Verify();
    end;

    [Test]
    procedure d_DM_41_First()
    // CLAIM: page DM, 41 rows in the view of filter 1; OpenEdit on a view without rows, then 1, First, Next.
    var
        P: TestPage "NLA DM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-21;R1;R21-41;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2First', 'true,K041/:R41;R41;R41;C41;');
        Observer.Expect('3Next', 'true,K040/:R40;R40;C40;');
        Observer.Expect('end', '');
        Observer.Expect('db', '41');
        Observer.Verify();
    end;

    [Test]
    procedure d_DB_3_First()
    // CLAIM: page DB, 3 rows in the view of filter 1; OpenEdit on a view without rows, then 1, First, Next.
    var
        P: TestPage "NLA DB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2First', 'true,K003/:R3;R3;C3;');
        Observer.Expect('3Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;
}
