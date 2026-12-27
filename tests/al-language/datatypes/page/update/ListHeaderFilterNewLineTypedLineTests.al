// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// A value is typed into "No." or Note on the new, empty line that a header filter leaves, after New(); then Close, First,
//   Next or an action with SaveRecord. n_<OnNewRecord kind>_<rows>_<typed field>_<step>. T0 = no OnNewRecord, Wn = it logs W,
//   Wr = it logs W_<Rec."No.">.<Batch>, Wx = it logs W_x<xRec."No.">.<Batch>. R[x...] and C[x...] are the row triggers with
//   the relation of xRec to Rec (-1, +1, =, or the number).
// Observed after each step: NoCtl/NoteCtl/KindCtl:triggers that ran (O = OnOpenPage, V/v = header validate, R/C =
//   OnAfterGetRecord/CurrRecord, W = OnNewRecord, A/a = start/end of the action, Q = OnQueryClosePage, X = OnClosePage,
//   R1-3 = rows 1 to 3 in turn); db = row count;rows that were not seeded as No/Batch/Note/Kind.
// Fixtures: ListHeaderFilterNewLineMatrixObjects.al, and "NLA Row" and "NLA Log" in ...ActionObjects.al.
// Measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27-29

codeunit 92300 "NLA Typed Line Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NLA Log";

    local procedure Initialize()
    var
        RowRow: Record "NLA Row";
        WriteLog: Record "NLA Write";
    begin
        RowRow.DeleteAll();
        WriteLog.DeleteAll();
        Log.Start();
        Observer.Discard();
    end;

    [Test]
    procedure n_T0_0_Key_Close()
    // CLAIM: page AT0, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;C[x]_;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_0_Key_First()
    // CLAIM: page AT0, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, First.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;C[x]_;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4First', 'false,//0:C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_0_Key_Next()
    // CLAIM: page AT0, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, Next.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;C[x]_;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4Next', 'true,//0:C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_0_Key_Save()
    // CLAIM: page AT0, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, action ASave.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;C[x]_;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4ASave', '//0:A_K001A;a_K001A;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_0_Note_Close()
    // CLAIM: page AT0, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;C[x]_;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_0_Note_First()
    // CLAIM: page AT0, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, First.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;C[x]_;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4First', 'false,//0:C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_0_Note_Next()
    // CLAIM: page AT0, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, Next.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;C[x]_;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4Next', 'true,//0:C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_0_Note_Save()
    // CLAIM: page AT0, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, action ASave.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;C[x]_;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4ASave', '//0:A_/t;a_/t;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_1_Key_Close()
    // CLAIM: page AT0, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_1_Key_First()
    // CLAIM: page AT0, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, First.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_1_Key_Next()
    // CLAIM: page AT0, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, Next.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4Next', 'true,//0:C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_1_Key_Save()
    // CLAIM: page AT0, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, action ASave.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4ASave', 'K001A//0:R[xK001A]_K001A;A_K001A;a_K001A;R[xK001A]1;');
        Observer.Expect('end', 'R[xK001]_K001A;');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_1_Note_Close()
    // CLAIM: page AT0, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_1_Note_First()
    // CLAIM: page AT0, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, First.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_1_Note_Next()
    // CLAIM: page AT0, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, Next.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4Next', 'true,//0:C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_1_Note_Save()
    // CLAIM: page AT0, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, action ASave.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4ASave', '/t/0:R[x]_;A_/t;a_/t;R[x]1;');
        Observer.Expect('end', 'R[xK001]_;');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_3_Key_Close()
    // CLAIM: page AT0, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_3_Key_First()
    // CLAIM: page AT0, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, First.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_3_Key_Next()
    // CLAIM: page AT0, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, Next.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4Next', 'true,//0:C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_3_Key_Save()
    // CLAIM: page AT0, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, action ASave.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4ASave', 'K001A//0:R[xK001A]_K001A;A_K001A;a_K001A;R[xK001A]2;');
        Observer.Expect('end', 'R[xK002]_K001A;');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_3_Note_Close()
    // CLAIM: page AT0, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_3_Note_First()
    // CLAIM: page AT0, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, First.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_3_Note_Next()
    // CLAIM: page AT0, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, Next.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4Next', 'true,//0:C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_T0_3_Note_Save()
    // CLAIM: page AT0, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, action ASave.
    var
        P: TestPage "NLA M AT0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C[x]_;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;C[x]_;');
        Observer.Expect('2New', '//0:C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4ASave', '/t/0:R[x]_;A_/t;a_/t;R[x]1;');
        Observer.Expect('end', 'R[xK001]_;');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_0_Key_Close()
    // CLAIM: page AWn, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W;C[x]_;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_0_Key_First()
    // CLAIM: page AWn, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, First.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W;C[x]_;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4First', 'false,//0:W;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_0_Key_Next()
    // CLAIM: page AWn, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, Next.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W;C[x]_;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4Next', 'true,//0:W;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_0_Key_Save()
    // CLAIM: page AWn, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, action ASave.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W;C[x]_;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4ASave', '//0:A_K001A;a_K001A;W;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_0_Note_Close()
    // CLAIM: page AWn, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W;C[x]_;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_0_Note_First()
    // CLAIM: page AWn, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, First.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W;C[x]_;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4First', 'false,//0:W;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_0_Note_Next()
    // CLAIM: page AWn, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, Next.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W;C[x]_;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4Next', 'true,//0:W;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_0_Note_Save()
    // CLAIM: page AWn, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, action ASave.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W;C[x]_;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4ASave', '//0:A_/t;a_/t;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_1_Key_Close()
    // CLAIM: page AWn, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_1_Key_First()
    // CLAIM: page AWn, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, First.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_1_Key_Next()
    // CLAIM: page AWn, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, Next.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4Next', 'true,//0:W;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_1_Key_Save()
    // CLAIM: page AWn, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, action ASave.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4ASave', 'K001A//0:R[xK001A]_K001A;A_K001A;a_K001A;R[xK001A]1;');
        Observer.Expect('end', 'R[xK001]_K001A;');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_1_Note_Close()
    // CLAIM: page AWn, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_1_Note_First()
    // CLAIM: page AWn, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, First.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_1_Note_Next()
    // CLAIM: page AWn, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, Next.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4Next', 'true,//0:W;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_1_Note_Save()
    // CLAIM: page AWn, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, action ASave.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4ASave', '/t/0:R[x]_;A_/t;a_/t;R[x]1;');
        Observer.Expect('end', 'R[xK001]_;');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_3_Key_Close()
    // CLAIM: page AWn, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_3_Key_First()
    // CLAIM: page AWn, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, First.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_3_Key_Next()
    // CLAIM: page AWn, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, Next.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4Next', 'true,//0:W;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_3_Key_Save()
    // CLAIM: page AWn, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, action ASave.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4ASave', 'K001A//0:R[xK001A]_K001A;A_K001A;a_K001A;R[xK001A]2;');
        Observer.Expect('end', 'R[xK002]_K001A;');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_3_Note_Close()
    // CLAIM: page AWn, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_3_Note_First()
    // CLAIM: page AWn, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, First.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_3_Note_Next()
    // CLAIM: page AWn, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, Next.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4Next', 'true,//0:W;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wn_3_Note_Save()
    // CLAIM: page AWn, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, action ASave.
    var
        P: TestPage "NLA M AWn";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W;C[x]_;W;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W;C[x]_;');
        Observer.Expect('2New', '//0:W;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4ASave', '/t/0:R[x]_;A_/t;a_/t;R[x]1;');
        Observer.Expect('end', 'R[xK001]_;');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_0_Key_Close()
    // CLAIM: page AWr, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_0_Key_First()
    // CLAIM: page AWr, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, First.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4First', 'false,//0:W_.0;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_0_Key_Next()
    // CLAIM: page AWr, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, Next.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4Next', 'true,//0:W_.0;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_0_Key_Save()
    // CLAIM: page AWr, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, action ASave.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4ASave', '//0:A_K001A;a_K001A;W_.0;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_0_Note_Close()
    // CLAIM: page AWr, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_0_Note_First()
    // CLAIM: page AWr, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, First.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4First', 'false,//0:W_.0;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_0_Note_Next()
    // CLAIM: page AWr, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, Next.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4Next', 'true,//0:W_.0;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_0_Note_Save()
    // CLAIM: page AWr, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, action ASave.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4ASave', '//0:A_/t;a_/t;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_1_Key_Close()
    // CLAIM: page AWr, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_1_Key_First()
    // CLAIM: page AWr, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, First.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_1_Key_Next()
    // CLAIM: page AWr, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, Next.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4Next', 'true,//0:W_.0;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_1_Key_Save()
    // CLAIM: page AWr, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, action ASave.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4ASave', 'K001A//0:R[xK001A]_K001A;A_K001A;a_K001A;R[xK001A]1;');
        Observer.Expect('end', 'R[xK001]_K001A;');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_1_Note_Close()
    // CLAIM: page AWr, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_1_Note_First()
    // CLAIM: page AWr, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, First.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_1_Note_Next()
    // CLAIM: page AWr, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, Next.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4Next', 'true,//0:W_.0;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_1_Note_Save()
    // CLAIM: page AWr, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, action ASave.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4ASave', '/t/0:R[x]_;A_/t;a_/t;R[x]1;');
        Observer.Expect('end', 'R[xK001]_;');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_3_Key_Close()
    // CLAIM: page AWr, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_3_Key_First()
    // CLAIM: page AWr, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, First.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_3_Key_Next()
    // CLAIM: page AWr, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, Next.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4Next', 'true,//0:W_.0;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_3_Key_Save()
    // CLAIM: page AWr, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, action ASave.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4ASave', 'K001A//0:R[xK001A]_K001A;A_K001A;a_K001A;R[xK001A]2;');
        Observer.Expect('end', 'R[xK002]_K001A;');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_3_Note_Close()
    // CLAIM: page AWr, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_3_Note_First()
    // CLAIM: page AWr, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, First.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_3_Note_Next()
    // CLAIM: page AWr, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, Next.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4Next', 'true,//0:W_.0;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wr_3_Note_Save()
    // CLAIM: page AWr, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, action ASave.
    var
        P: TestPage "NLA M AWr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_.0;C[x]_;W_.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_.0;C[x]_;');
        Observer.Expect('2New', '//0:W_.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4ASave', '/t/0:R[x]_;A_/t;a_/t;R[x]1;');
        Observer.Expect('end', 'R[xK001]_;');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_0_Key_Close()
    // CLAIM: page AWx, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('2New', '//0:W_x.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_0_Key_First()
    // CLAIM: page AWx, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, First.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('2New', '//0:W_x.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4First', 'false,//0:W_xK001A.0;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_0_Key_Next()
    // CLAIM: page AWx, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, Next.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('2New', '//0:W_x.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4Next', 'true,//0:W_xK001A.0;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_0_Key_Save()
    // CLAIM: page AWx, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, action ASave.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('2New', '//0:W_x.0;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4ASave', '//0:A_K001A;a_K001A;W_x.1;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_0_Note_Close()
    // CLAIM: page AWx, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('2New', '//0:W_x.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_0_Note_First()
    // CLAIM: page AWx, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, First.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('2New', '//0:W_x.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4First', 'false,//0:W_x.0;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_0_Note_Next()
    // CLAIM: page AWx, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, Next.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('2New', '//0:W_x.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4Next', 'true,//0:W_x.0;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_0_Note_Save()
    // CLAIM: page AWx, 0 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, action ASave.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('2New', '//0:W_x.0;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4ASave', '//0:A_/t;a_/t;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_1_Key_Close()
    // CLAIM: page AWx, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_xK001.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK001.1;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_1_Key_First()
    // CLAIM: page AWx, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, First.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_xK001.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK001.1;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_1_Key_Next()
    // CLAIM: page AWx, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, Next.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_xK001.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK001.1;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4Next', 'true,//0:W_xK001.1;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_1_Key_Save()
    // CLAIM: page AWx, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, action ASave.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_xK001.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK001.1;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4ASave', 'K001A//0:R[xK001A]_K001A;A_K001A;a_K001A;R[xK001A]1;');
        Observer.Expect('end', 'R[xK001]_K001A;');
        Observer.Expect('db', '2;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_1_Note_Close()
    // CLAIM: page AWx, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_xK001.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK001.1;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_1_Note_First()
    // CLAIM: page AWx, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, First.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_xK001.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK001.1;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_1_Note_Next()
    // CLAIM: page AWx, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, Next.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_xK001.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK001.1;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4Next', 'true,//0:W_xK001.1;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_1_Note_Save()
    // CLAIM: page AWx, 1 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, action ASave.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x=]1;C[x]1;W_xK001.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK001.1;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4ASave', '/t/0:R[x]_;A_/t;a_/t;R[x]1;');
        Observer.Expect('end', 'R[xK001]_;');
        Observer.Expect('db', '2;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_3_Key_Close()
    // CLAIM: page AWx, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_xK003.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK003.1;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_3_Key_First()
    // CLAIM: page AWx, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, First.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_xK003.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK003.1;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_3_Key_Next()
    // CLAIM: page AWx, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, Next.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_xK003.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK003.1;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4Next', 'true,//0:W_xK003.1;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_3_Key_Save()
    // CLAIM: page AWx, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoCtl := K001A, action ASave.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_xK003.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK003.1;C[x]_;');
        Observer.Expect('3type', 'K001A//0:');
        Observer.Expect('4ASave', 'K001A//0:R[xK001A]_K001A;A_K001A;a_K001A;R[xK001A]2;');
        Observer.Expect('end', 'R[xK002]_K001A;');
        Observer.Expect('db', '4;K001A/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_3_Note_Close()
    // CLAIM: page AWx, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_xK003.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK003.1;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_3_Note_First()
    // CLAIM: page AWx, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, First.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('4First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_xK003.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK003.1;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4First', 'true,K001//0:R[x=]1;R[x=]1;C[x=]1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_3_Note_Next()
    // CLAIM: page AWx, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, Next.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_xK003.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK003.1;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4Next', 'true,//0:W_xK003.1;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;

    [Test]
    procedure n_Wx_3_Note_Save()
    // CLAIM: page AWx, 3 row(s) in the view; OpenEdit, then header filter 1, New(), NoteCtl := t, action ASave.
    var
        P: TestPage "NLA M AWx";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('3type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.ASave.Invoke();
        Observer.Observe('4ASave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;W_x.0;C[x]_;W_x.0;C[x]_;');
        Observer.Expect('1f1', '//0:V;v;R[x]1;R[x-1]2-3;R[xK003]1;R[x=]1;C[x]1;W_xK003.1;C[x]_;');
        Observer.Expect('2New', '//0:W_xK003.1;C[x]_;');
        Observer.Expect('3type', '/t/0:');
        Observer.Expect('4ASave', '/t/0:R[x]_;A_/t;a_/t;R[x]1;');
        Observer.Expect('end', 'R[xK001]_;');
        Observer.Expect('db', '4;/0/t/0');
        Observer.Verify();
    end;
}
