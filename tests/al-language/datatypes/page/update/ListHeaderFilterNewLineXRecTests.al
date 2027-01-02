// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// xRec on the new line: OnNewRecord logs W<BelowxRec>_x<xRec."No.">; R[x...] and C[x...] are the row triggers with the relation of
//   xRec to Rec (-1, +1, =, or the number). XA ascending, XD descending view, XS SourceTableView Kind = 0, XM MarkedOnly (rows of
//   Kind 0 marked). XS and XM have one more row, K099 of Kind 1, outside the view.
// Observed after each step: NoCtl/NoteCtl/KindCtl:triggers that ran (O = OnOpenPage, V/v = header validate, R/C = OnAfterGetRecord/CurrRecord,
//   W = OnNewRecord, A/a = start/end of the action, I = OnInsert, S = subscriber, E = table extension, R1-3 = rows 1 to 3 in turn);
//   db = row count;rows that were not seeded as No/Batch/Note/Kind.
// Fixtures: ListHeaderFilterNewLineReviewObjects.al, and "NLA Row" and "NLA Log" in ...ActionObjects.al.
// Measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27-29

codeunit 80173 "NLA New Line xRec Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NLA Log";

    local procedure Initialize()
    var
        RowPlain: Record "NLA Row";
    begin
        RowPlain.DeleteAll();
        Log.Start();
        Observer.Discard();
    end;

    [Test]
    procedure c_XA_1_Action()
    // CLAIM: page XA, 1 row(s) in the view; OpenEdit, then header filter 1, action CNone.
    var
        P: TestPage "NLA R XA";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.CNone.Invoke();
        Observer.Observe('2CNone', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', '/new/0:V;v;R[x]1;R[x=]1;C[x]1;W1_xK001;C[x]_;');
        Observer.Expect('2CNone', '/new/0:R[x]_;A_/new;a_/new;R[x]1;R[x=]1;R[x=]1;C[x=]1;W1_xK001;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure c_XA_4_Action()
    // CLAIM: page XA, 4 row(s) in the view; OpenEdit, then header filter 1, action CNone.
    var
        P: TestPage "NLA R XA";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 4);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.CNone.Invoke();
        Observer.Observe('2CNone', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', '/new/0:V;v;R[x]1;R[x-1]2-4;R[xK004]1;R[x=]1;C[x]1;W1_xK004;C[x]_;');
        Observer.Expect('2CNone', '/new/0:R[x]_;A_/new;a_/new;R[x]1;R[x=]1;R[x-1]2-4;R[xK004]1;R[x=]1;C[x=]1;W1_xK004;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4');
        Observer.Verify();
    end;

    [Test]
    procedure c_XA_20_Action()
    // CLAIM: page XA, 20 row(s) in the view; OpenEdit, then header filter 1, action CNone.
    var
        P: TestPage "NLA R XA";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.CNone.Invoke();
        Observer.Observe('2CNone', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', '/new/0:V;v;R[x]1;R[x-1]2-20;R[xK020]1;R[x=]1;C[x]1;W1_xK020;C[x]_;');
        Observer.Expect('2CNone', '/new/0:R[x]_;A_/new;a_/new;R[x]1;R[x=]1;R[x-1]2-20;R[xK020]1;R[x=]1;C[x=]1;W1_xK020;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '20');
        Observer.Verify();
    end;

    [Test]
    procedure c_XD_2_Action()
    // CLAIM: page XD, 2 row(s) in the view; OpenEdit, then header filter 1, action CNone.
    var
        P: TestPage "NLA R XD";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 2);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.CNone.Invoke();
        Observer.Observe('2CNone', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', '/new/0:V;v;R[x]1;R[x-1]2;R[x+1]1;R[x=]1;C[x]1;W1_xK001;C[x]_;');
        Observer.Expect('2CNone', '/new/0:R[x]_;A_/new;a_/new;R[x]1;R[x=]1;R[x-1]2;R[x+1]1;R[x=]1;C[x=]1;W1_xK001;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2');
        Observer.Verify();
    end;

    [Test]
    procedure c_XD_20_Action()
    // CLAIM: page XD, 20 row(s) in the view; OpenEdit, then header filter 1, action CNone.
    var
        P: TestPage "NLA R XD";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.CNone.Invoke();
        Observer.Observe('2CNone', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', '/new/0:V;v;R[x]1;R[x-1]2-20;R[xK020]1;R[x=]1;C[x]1;W1_xK001;C[x]_;');
        Observer.Expect('2CNone', '/new/0:R[x]_;A_/new;a_/new;R[x]1;R[x=]1;R[x-1]2-20;R[xK020]1;R[x=]1;C[x=]1;W1_xK001;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '20');
        Observer.Verify();
    end;

    [Test]
    procedure c_XD_60_Action()
    // CLAIM: page XD, 60 row(s) in the view; OpenEdit, then header filter 1, action CNone.
    var
        P: TestPage "NLA R XD";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 60);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.CNone.Invoke();
        Observer.Observe('2CNone', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', '/new/0:V;v;R[x]1;R[x-1]2-21;R[xK021]1;R[xK001]21;R[x-1]22-41;R[xK041]1;R[x=]1;C[x]1;W1_xK001;C[x]_;');
        Observer.Expect('2CNone', '/new/0:R[x]_;A_/new;a_/new;R[x]1;R[x=]1;R[x-1]2-21;R[xK021]1;R[xK001]21;R[x-1]22-41;R[xK041]1;R[xK001]41;R[x-1]42-60;R[xK060]1;R[x=]1;C[x=]1;W1_xK001;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '60');
        Observer.Verify();
    end;

    [Test]
    procedure c_XA_2_New()
    // CLAIM: page XA, 2 row(s) in the view; OpenEdit, then header filter 1, New().
    var
        P: TestPage "NLA R XA";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 2);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', '/new/0:V;v;R[x]1;R[x-1]2;R[x+1]1;R[x=]1;C[x]1;W1_xK002;C[x]_;');
        Observer.Expect('2New', '/new/0:W1_xK002;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2');
        Observer.Verify();
    end;

    [Test]
    procedure c_XA_45_New()
    // CLAIM: page XA, 45 row(s) in the view; OpenEdit, then header filter 1, New().
    var
        P: TestPage "NLA R XA";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', 'K001//0:V;v;R[x]1;R[x-1]2-20;R[xK020]1;R[xK001]20;R[x-1]21-40;R[xK040]1;R[x=]1;C[x]1;');
        Observer.Expect('2New', '/new/0:W1_xK045;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;

    [Test]
    procedure c_XA_60_New()
    // CLAIM: page XA, 60 row(s) in the view; OpenEdit, then header filter 1, New().
    var
        P: TestPage "NLA R XA";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 60);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', 'K001//0:V;v;R[x]1;R[x-1]2-20;R[xK020]1;R[xK001]20;R[x-1]21-40;R[xK040]1;R[x=]1;C[x]1;');
        Observer.Expect('2New', '/new/0:W1_xK060;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '60');
        Observer.Verify();
    end;

    [Test]
    procedure c_XD_1_New()
    // CLAIM: page XD, 1 row(s) in the view; OpenEdit, then header filter 1, New().
    var
        P: TestPage "NLA R XD";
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
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', '/new/0:V;v;R[x]1;R[x=]1;C[x]1;W1_xK001;C[x]_;');
        Observer.Expect('2New', '/new/0:W1_xK001;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure c_XD_4_New()
    // CLAIM: page XD, 4 row(s) in the view; OpenEdit, then header filter 1, New().
    var
        P: TestPage "NLA R XD";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 4);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', '/new/0:V;v;R[x]1;R[x-1]2-4;R[xK004]1;R[x=]1;C[x]1;W1_xK001;C[x]_;');
        Observer.Expect('2New', '/new/0:W1_xK001;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4');
        Observer.Verify();
    end;

    [Test]
    procedure c_XD_45_New()
    // CLAIM: page XD, 45 row(s) in the view; OpenEdit, then header filter 1, New().
    var
        P: TestPage "NLA R XD";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', '/new/0:V;v;R[x]1;R[x-1]2-21;R[xK021]1;R[xK001]21;R[x-1]22-41;R[xK041]1;R[x=]1;C[x]1;W1_xK001;C[x]_;');
        Observer.Expect('2New', '/new/0:W1_xK001;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;

    [Test]
    procedure c_XS_4_Action()
    // CLAIM: page XS, 4 row(s) in the view, plus row K099 of Kind 1; OpenEdit, then header filter 1, action CNone.
    var
        P: TestPage "NLA R XS";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 4);
        Log.Seed('K099', 1, 99, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.CNone.Invoke();
        Observer.Observe('2CNone', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', '/new/0:V;v;R[x]1;R[x-1]2-4;R[xK004]1;R[x=]1;C[x]1;W1_xK004;C[x]_;');
        Observer.Expect('2CNone', '/new/0:R[x]_;A_/new;a_/new;R[x]1;R[x=]1;R[x-1]2-4;R[xK004]1;R[x=]1;C[x=]1;W1_xK004;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '5');
        Observer.Verify();
    end;

    [Test]
    procedure c_XS_20_New()
    // CLAIM: page XS, 20 row(s) in the view, plus row K099 of Kind 1; OpenEdit, then header filter 1, New().
    var
        P: TestPage "NLA R XS";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        Log.Seed('K099', 1, 99, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', '/new/0:V;v;R[x]1;R[x-1]2-20;R[xK020]1;R[x=]1;C[x]1;W1_xK020;C[x]_;');
        Observer.Expect('2New', '/new/0:W1_xK020;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure c_XM_4_Action()
    // CLAIM: page XM, 4 row(s) in the view, plus row K099 of Kind 1; OpenEdit, then header filter 1, action CNone.
    var
        P: TestPage "NLA R XM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 4);
        Log.Seed('K099', 1, 99, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.CNone.Invoke();
        Observer.Observe('2CNone', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', '/new/0:V;v;R[x]1;R[x-1]2-4;R[xK004]1;R[x=]1;C[x]1;W1_xK004;C[x]_;');
        Observer.Expect('2CNone', '/new/0:R[x]_;A_/new;a_/new;R[x]1;R[x=]1;R[x-1]2-4;R[xK004]1;R[x=]1;C[x=]1;W1_xK004;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '5');
        Observer.Verify();
    end;

    [Test]
    procedure c_XM_20_New()
    // CLAIM: page XM, 20 row(s) in the view, plus row K099 of Kind 1; OpenEdit, then header filter 1, New().
    var
        P: TestPage "NLA R XM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        Log.Seed('K099', 1, 99, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/0:O;W1_x;C[x]_;W1_x;C[x]_;');
        Observer.Expect('1f1', '/new/0:V;v;R[x]1;R[x-1]2-20;R[xK020]1;R[x=]1;C[x]1;W1_xK020;C[x]_;');
        Observer.Expect('2New', '/new/0:W1_xK020;C[x]_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;
}
