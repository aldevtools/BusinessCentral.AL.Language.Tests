// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// Two calls after an action stored the new line. b_[N|Q|K]o<store><call><call>: S = SaveRecord, F = Update(false),
//   T = Update(true), A = Note := 'y', K = "No." := '', C = Close. b_o = no OnNewRecord (stored row outside the view),
//   b_No = OnNewRecord sets Batch (inside), b_Qo / b_Ko = also OnQueryClosePage / OnClosePage.
// x_[N]<calls>_<rows>_<step> = no key is assigned: assign Note, SaveRecord, assign again (then nothing, Update or SaveRecord).
// The cells b_oSAS and b_NoSAS are in ListHeaderFilterNewLineAfterStoreTests.al (b_SaveAssignSave, b_NSaveAssignSave).
// Observed after each step: NoCtl/NoteCtl/KindCtl:triggers that ran (O = OnOpenPage, V/v = header validate, R/C =
//   OnAfterGetRecord/CurrRecord, W = OnNewRecord, A/a = start/end of the action, Q = OnQueryClosePage, X = OnClosePage,
//   R1-3 = rows 1 to 3 in turn); db = row count;rows that were not seeded as No/Batch/Note/Kind.
// Fixtures: ListHeaderFilterNewLineMatrixObjects.al, and "NLA Row" and "NLA Log" in ...ActionObjects.al.
// Measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27-29

codeunit 92301 "NLA Two Calls Tests"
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
    procedure b_oSSS()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSSS, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSSS.Invoke();
        Observer.Observe('2AoSSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSSS', '//0:R_;A_;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSSF()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSSF, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSSF.Invoke();
        Observer.Observe('2AoSSF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSSF', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSST()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSST, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSST.Invoke();
        Observer.Observe('2AoSST', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSST', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSSA()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSSA, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSSA.Invoke();
        Observer.Observe('2AoSSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSSA', '//0:R_;A_;a_K001A/y;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSSK()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSSK, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSSK.Invoke();
        Observer.Observe('2AoSSK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSSK', '//0:R_;A_;a_/x;R1;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSSC()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSSC.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSSC.Invoke();
        Observer.Observe('2AoSSC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSSC', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSFS()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSFS, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSFS.Invoke();
        Observer.Observe('2AoSFS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSFS', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSFF()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSFF, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSFF.Invoke();
        Observer.Observe('2AoSFF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSFF', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSFT()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSFT, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSFT.Invoke();
        Observer.Observe('2AoSFT', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSFT', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSFA()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSFA, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSFA.Invoke();
        Observer.Observe('2AoSFA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSFA', 'K002//0:R_;A_;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSFK()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSFK, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSFK.Invoke();
        Observer.Observe('2AoSFK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSFK', 'K001//0:R_;A_;a_/x;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSFC()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSFC.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSFC.Invoke();
        Observer.Observe('2AoSFC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSFC', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSTS()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSTS, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSTS.Invoke();
        Observer.Observe('2AoSTS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSTS', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSTF()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSTF, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSTF.Invoke();
        Observer.Observe('2AoSTF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSTF', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSTT()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSTT, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSTT.Invoke();
        Observer.Observe('2AoSTT', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSTT', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSTA()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSTA, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSTA.Invoke();
        Observer.Observe('2AoSTA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSTA', 'K002//0:R_;A_;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSTK()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSTK, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSTK.Invoke();
        Observer.Observe('2AoSTK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSTK', 'K001//0:R_;A_;a_/x;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSTC()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSTC.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSTC.Invoke();
        Observer.Observe('2AoSTC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSTC', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSAF()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSAF, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSAF.Invoke();
        Observer.Observe('2AoSAF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSAF', 'K002//0:R_;A_;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSAT()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSAT, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSAT.Invoke();
        Observer.Observe('2AoSAT', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSAT', 'K002//0:R_;A_;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSAA()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSAA, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSAA.Invoke();
        Observer.Observe('2AoSAA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSAA', '//0:R_;A_;a_K001A/y;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSAK()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSAK, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSAK.Invoke();
        Observer.Observe('2AoSAK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSAK', '//0:R_;A_;a_/y;R1;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSAC()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSAC.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSAC.Invoke();
        Observer.Observe('2AoSAC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSAC', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSKS()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSKS.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Observer.Discard();
        asserterror P.AoSKS.Invoke();
        Observer.Observe('2AoSKS', GetLastErrorText());
        Observer.Expect('2AoSKS', 'The NLA Row does not exist. Identification fields and values: No.=''''');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSKF()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSKF, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSKF.Invoke();
        Observer.Observe('2AoSKF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSKF', 'K001//0:R_;A_;a_/x;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSKT()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSKT.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Observer.Discard();
        asserterror P.AoSKT.Invoke();
        Observer.Observe('2AoSKT', GetLastErrorText());
        Observer.Expect('2AoSKT', 'The NLA Row does not exist. Identification fields and values: No.=''''');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSKA()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSKA, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSKA.Invoke();
        Observer.Observe('2AoSKA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSKA', '//0:R_;A_;a_/y;R1;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSKK()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSKK, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSKK.Invoke();
        Observer.Observe('2AoSKK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSKK', '//0:R_;A_;a_/x;R1;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSKC()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSKC.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSKC.Invoke();
        Observer.Observe('2AoSKC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSKC', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSCS()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCS.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCS.Invoke();
        Observer.Observe('2AoSCS', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSCS', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSCF()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCF.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCF.Invoke();
        Observer.Observe('2AoSCF', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSCF', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSCT()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCT.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCT.Invoke();
        Observer.Observe('2AoSCT', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSCT', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSCA()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCA.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCA.Invoke();
        Observer.Observe('2AoSCA', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSCA', 'R_;A_;a_/y;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSCK()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCK.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCK.Invoke();
        Observer.Observe('2AoSCK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSCK', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oSCC()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCC.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCC.Invoke();
        Observer.Observe('2AoSCC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoSCC', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTSS()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTSS, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTSS.Invoke();
        Observer.Observe('2AoTSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTSS', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTSF()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTSF, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTSF.Invoke();
        Observer.Observe('2AoTSF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTSF', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTST()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTST, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTST.Invoke();
        Observer.Observe('2AoTST', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTST', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTSA()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTSA, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTSA.Invoke();
        Observer.Observe('2AoTSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTSA', 'K002//0:R_;A_;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTSK()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTSK, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTSK.Invoke();
        Observer.Observe('2AoTSK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTSK', 'K001//0:R_;A_;a_/x;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTSC()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTSC.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTSC.Invoke();
        Observer.Observe('2AoTSC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTSC', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTFS()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTFS, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTFS.Invoke();
        Observer.Observe('2AoTFS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTFS', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTFF()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTFF, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTFF.Invoke();
        Observer.Observe('2AoTFF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTFF', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTFT()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTFT, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTFT.Invoke();
        Observer.Observe('2AoTFT', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTFT', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTFA()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTFA, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTFA.Invoke();
        Observer.Observe('2AoTFA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTFA', 'K002//0:R_;A_;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTFK()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTFK, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTFK.Invoke();
        Observer.Observe('2AoTFK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTFK', 'K001//0:R_;A_;a_/x;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTFC()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTFC.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTFC.Invoke();
        Observer.Observe('2AoTFC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTFC', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTTS()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTTS, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTTS.Invoke();
        Observer.Observe('2AoTTS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTTS', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTTF()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTTF, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTTF.Invoke();
        Observer.Observe('2AoTTF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTTF', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTTT()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTTT, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTTT.Invoke();
        Observer.Observe('2AoTTT', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTTT', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTTA()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTTA, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTTA.Invoke();
        Observer.Observe('2AoTTA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTTA', 'K002//0:R_;A_;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTTK()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTTK, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTTK.Invoke();
        Observer.Observe('2AoTTK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTTK', 'K001//0:R_;A_;a_/x;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTTC()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTTC.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTTC.Invoke();
        Observer.Observe('2AoTTC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTTC', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTAS()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTAS, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTAS.Invoke();
        Observer.Observe('2AoTAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTAS', 'K002//0:R_;A_;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTAF()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTAF, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTAF.Invoke();
        Observer.Observe('2AoTAF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTAF', 'K002//0:R_;A_;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTAT()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTAT, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTAT.Invoke();
        Observer.Observe('2AoTAT', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTAT', 'K002//0:R_;A_;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTAA()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTAA, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTAA.Invoke();
        Observer.Observe('2AoTAA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTAA', 'K002//0:R_;A_;a_K001A/y;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTAK()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTAK, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTAK.Invoke();
        Observer.Observe('2AoTAK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTAK', 'K001//0:R_;A_;a_/y;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTAC()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTAC.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTAC.Invoke();
        Observer.Observe('2AoTAC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTAC', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTKS()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTKS.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Observer.Discard();
        asserterror P.AoTKS.Invoke();
        Observer.Observe('2AoTKS', GetLastErrorText());
        Observer.Expect('2AoTKS', 'The NLA Row does not exist. Identification fields and values: No.=''''');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTKF()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTKF, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTKF.Invoke();
        Observer.Observe('2AoTKF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTKF', 'K001//0:R_;A_;a_/x;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTKT()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTKT.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Observer.Discard();
        asserterror P.AoTKT.Invoke();
        Observer.Observe('2AoTKT', GetLastErrorText());
        Observer.Expect('2AoTKT', 'The NLA Row does not exist. Identification fields and values: No.=''''');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTKA()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTKA, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTKA.Invoke();
        Observer.Observe('2AoTKA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTKA', 'K001//0:R_;A_;a_/y;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTKK()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTKK, First, Next.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTKK.Invoke();
        Observer.Observe('2AoTKK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTKK', 'K001//0:R_;A_;a_/x;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTKC()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTKC.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTKC.Invoke();
        Observer.Observe('2AoTKC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTKC', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTCS()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCS.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCS.Invoke();
        Observer.Observe('2AoTCS', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTCS', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTCF()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCF.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCF.Invoke();
        Observer.Observe('2AoTCF', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTCF', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTCT()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCT.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCT.Invoke();
        Observer.Observe('2AoTCT', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTCT', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTCA()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCA.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCA.Invoke();
        Observer.Observe('2AoTCA', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTCA', 'R_;A_;a_/y;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTCK()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCK.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCK.Invoke();
        Observer.Observe('2AoTCK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTCK', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_oTCC()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCC.
    var
        P: TestPage "NLA M B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCC.Invoke();
        Observer.Observe('2AoTCC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AoTCC', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSSS()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSSS, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSSS.Invoke();
        Observer.Observe('2AoSSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSSS', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSSF()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSSF, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSSF.Invoke();
        Observer.Observe('2AoSSF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSSF', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSST()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSST, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSST.Invoke();
        Observer.Observe('2AoSST', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSST', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSSA()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSSA, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSSA.Invoke();
        Observer.Observe('2AoSSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSSA', 'K001A/y/4:R_/new;A_/new;a_K001A/y;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSSK()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSSK, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSSK.Invoke();
        Observer.Observe('2AoSSK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSSK', 'K001A/x/4:R_/new;A_/new;a_/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSSC()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSSC.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSSC.Invoke();
        Observer.Observe('2AoSSC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSSC', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSFS()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSFS, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSFS.Invoke();
        Observer.Observe('2AoSFS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSFS', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSFF()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSFF, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSFF.Invoke();
        Observer.Observe('2AoSFF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSFF', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSFT()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSFT, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSFT.Invoke();
        Observer.Observe('2AoSFT', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSFT', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSFA()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSFA, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSFA.Invoke();
        Observer.Observe('2AoSFA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSFA', 'K001A/x/4:R_/new;A_/new;a_K001A/y;R_K001A/y;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSFK()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSFK, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSFK.Invoke();
        Observer.Observe('2AoSFK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSFK', 'K001//0:R_/new;A_/new;a_/x;R1;R1;R_K001A/x;R2-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSFC()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSFC.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSFC.Invoke();
        Observer.Observe('2AoSFC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSFC', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSTS()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSTS, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSTS.Invoke();
        Observer.Observe('2AoSTS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSTS', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSTF()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSTF, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSTF.Invoke();
        Observer.Observe('2AoSTF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSTF', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSTT()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSTT, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSTT.Invoke();
        Observer.Observe('2AoSTT', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSTT', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSTA()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSTA, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSTA.Invoke();
        Observer.Observe('2AoSTA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSTA', 'K001A/x/4:R_/new;A_/new;a_K001A/y;R_K001A/y;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSTK()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSTK, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSTK.Invoke();
        Observer.Observe('2AoSTK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSTK', 'K001//0:R_/new;A_/new;a_/x;R1;R1;R_K001A/x;R2-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSTC()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSTC.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSTC.Invoke();
        Observer.Observe('2AoSTC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSTC', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSAF()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSAF, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSAF.Invoke();
        Observer.Observe('2AoSAF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSAF', 'K001A/x/4:R_/new;A_/new;a_K001A/y;R_K001A/y;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSAT()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSAT, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSAT.Invoke();
        Observer.Observe('2AoSAT', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSAT', 'K001A/y/4:R_/new;A_/new;a_K001A/y;R_K001A/y;R_K001A/y;R2-3;R_K001A/y;R1;R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y/4:R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSAA()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSAA, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSAA.Invoke();
        Observer.Observe('2AoSAA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSAA', 'K001A/y/4:R_/new;A_/new;a_K001A/y;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSAK()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSAK, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSAK.Invoke();
        Observer.Observe('2AoSAK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSAK', 'K001A/x/4:R_/new;A_/new;a_/y;R1;R_K001A/x;R_K001A/x;C_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSAC()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSAC.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSAC.Invoke();
        Observer.Observe('2AoSAC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSAC', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSKS()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSKS.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Observer.Discard();
        asserterror P.AoSKS.Invoke();
        Observer.Observe('2AoSKS', GetLastErrorText());
        Observer.Expect('2AoSKS', 'The NLA Row does not exist. Identification fields and values: No.=''''');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSKF()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSKF, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSKF.Invoke();
        Observer.Observe('2AoSKF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSKF', 'K001//0:R_/new;A_/new;a_/x;R1;R1;R_K001A/x;R2-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSKT()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSKT.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Observer.Discard();
        asserterror P.AoSKT.Invoke();
        Observer.Observe('2AoSKT', GetLastErrorText());
        Observer.Expect('2AoSKT', 'The NLA Row does not exist. Identification fields and values: No.=''''');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSKA()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSKA, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSKA.Invoke();
        Observer.Observe('2AoSKA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSKA', 'K001A/x/4:R_/new;A_/new;a_/y;R1;R_K001A/x;R_K001A/x;C_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSKK()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSKK, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSKK.Invoke();
        Observer.Observe('2AoSKK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSKK', 'K001A/x/4:R_/new;A_/new;a_/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSKC()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSKC.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSKC.Invoke();
        Observer.Observe('2AoSKC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSKC', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSCS()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCS.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCS.Invoke();
        Observer.Observe('2AoSCS', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCS', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSCF()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCF.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCF.Invoke();
        Observer.Observe('2AoSCF', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCF', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSCT()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCT.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCT.Invoke();
        Observer.Observe('2AoSCT', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCT', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSCA()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCA.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCA.Invoke();
        Observer.Observe('2AoSCA', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCA', 'R_/new;A_/new;a_/y;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSCK()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCK.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCK.Invoke();
        Observer.Observe('2AoSCK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCK', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoSCC()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCC.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCC.Invoke();
        Observer.Observe('2AoSCC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCC', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTSS()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTSS, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTSS.Invoke();
        Observer.Observe('2AoTSS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTSS', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTSF()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTSF, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTSF.Invoke();
        Observer.Observe('2AoTSF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTSF', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTST()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTST, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTST.Invoke();
        Observer.Observe('2AoTST', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTST', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTSA()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTSA, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTSA.Invoke();
        Observer.Observe('2AoTSA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTSA', 'K001A/x/4:R_/new;A_/new;a_K001A/y;R_K001A/y;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTSK()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTSK, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTSK.Invoke();
        Observer.Observe('2AoTSK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTSK', 'K001//0:R_/new;A_/new;a_/x;R1;R1;R_K001A/x;R2-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTSC()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTSC.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTSC.Invoke();
        Observer.Observe('2AoTSC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTSC', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTFS()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTFS, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTFS.Invoke();
        Observer.Observe('2AoTFS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTFS', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTFF()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTFF, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTFF.Invoke();
        Observer.Observe('2AoTFF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTFF', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTFT()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTFT, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTFT.Invoke();
        Observer.Observe('2AoTFT', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTFT', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTFA()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTFA, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTFA.Invoke();
        Observer.Observe('2AoTFA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTFA', 'K001A/x/4:R_/new;A_/new;a_K001A/y;R_K001A/y;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTFK()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTFK, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTFK.Invoke();
        Observer.Observe('2AoTFK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTFK', 'K001//0:R_/new;A_/new;a_/x;R1;R1;R_K001A/x;R2-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTFC()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTFC.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTFC.Invoke();
        Observer.Observe('2AoTFC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTFC', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTTS()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTTS, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTTS.Invoke();
        Observer.Observe('2AoTTS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTTS', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTTF()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTTF, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTTF.Invoke();
        Observer.Observe('2AoTTF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTTF', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTTT()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTTT, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTTT.Invoke();
        Observer.Observe('2AoTTT', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTTT', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTTA()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTTA, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTTA.Invoke();
        Observer.Observe('2AoTTA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTTA', 'K001A/x/4:R_/new;A_/new;a_K001A/y;R_K001A/y;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTTK()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTTK, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTTK.Invoke();
        Observer.Observe('2AoTTK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTTK', 'K001//0:R_/new;A_/new;a_/x;R1;R1;R_K001A/x;R2-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTTC()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTTC.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTTC.Invoke();
        Observer.Observe('2AoTTC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTTC', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTAS()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTAS, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTAS.Invoke();
        Observer.Observe('2AoTAS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTAS', 'K001A/y/4:R_/new;A_/new;a_K001A/y;R_K001A/y;R_K001A/y;R2-3;R_K001A/y;R1;R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y/4:R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTAF()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTAF, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTAF.Invoke();
        Observer.Observe('2AoTAF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTAF', 'K001A/x/4:R_/new;A_/new;a_K001A/y;R_K001A/y;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTAT()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTAT, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTAT.Invoke();
        Observer.Observe('2AoTAT', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTAT', 'K001A/y/4:R_/new;A_/new;a_K001A/y;R_K001A/y;R_K001A/y;R2-3;R_K001A/y;R1;R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/y/4:R_K001A/y;R_K001A/y;C_K001A/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTAA()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTAA, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTAA.Invoke();
        Observer.Observe('2AoTAA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTAA', 'K001A/x/4:R_/new;A_/new;a_K001A/y;R_K001A/y;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTAK()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTAK, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTAK.Invoke();
        Observer.Observe('2AoTAK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTAK', 'K001//0:R_/new;A_/new;a_/y;R1;R1;R_K001A/x;R2-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTAC()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTAC.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTAC.Invoke();
        Observer.Observe('2AoTAC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTAC', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTKS()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTKS.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Observer.Discard();
        asserterror P.AoTKS.Invoke();
        Observer.Observe('2AoTKS', GetLastErrorText());
        Observer.Expect('2AoTKS', 'The NLA Row does not exist. Identification fields and values: No.=''''');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTKF()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTKF, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTKF.Invoke();
        Observer.Observe('2AoTKF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTKF', 'K001//0:R_/new;A_/new;a_/x;R1;R1;R_K001A/x;R2-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTKT()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTKT.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Observer.Discard();
        asserterror P.AoTKT.Invoke();
        Observer.Observe('2AoTKT', GetLastErrorText());
        Observer.Expect('2AoTKT', 'The NLA Row does not exist. Identification fields and values: No.=''''');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTKA()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTKA, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTKA.Invoke();
        Observer.Observe('2AoTKA', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTKA', 'K001//0:R_/new;A_/new;a_/y;R1;R1;R_K001A/x;R2-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTKK()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTKK, First, Next.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTKK.Invoke();
        Observer.Observe('2AoTKK', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTKK', 'K001//0:R_/new;A_/new;a_/x;R1;R1;R_K001A/x;R2-3;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001//0:');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTKC()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTKC.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTKC.Invoke();
        Observer.Observe('2AoTKC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTKC', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTCS()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCS.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCS.Invoke();
        Observer.Observe('2AoTCS', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCS', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTCF()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCF.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCF.Invoke();
        Observer.Observe('2AoTCF', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCF', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTCT()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCT.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCT.Invoke();
        Observer.Observe('2AoTCT', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCT', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTCA()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCA.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCA.Invoke();
        Observer.Observe('2AoTCA', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCA', 'R_/new;A_/new;a_/y;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTCK()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCK.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCK.Invoke();
        Observer.Observe('2AoTCK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCK', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NoTCC()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCC.
    var
        P: TestPage "NLA M BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCC.Invoke();
        Observer.Observe('2AoTCC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCC', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoSSC()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSSC.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSSC.Invoke();
        Observer.Observe('2AoSSC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSSC', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoSFC()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSFC.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSFC.Invoke();
        Observer.Observe('2AoSFC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSFC', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoSTC()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSTC.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSTC.Invoke();
        Observer.Observe('2AoSTC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSTC', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoSAC()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSAC.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSAC.Invoke();
        Observer.Observe('2AoSAC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSAC', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoSKC()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSKC.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSKC.Invoke();
        Observer.Observe('2AoSKC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSKC', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoSCS()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCS.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCS.Invoke();
        Observer.Observe('2AoSCS', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCS', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoSCF()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCF.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCF.Invoke();
        Observer.Observe('2AoSCF', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCF', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoSCT()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCT.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCT.Invoke();
        Observer.Observe('2AoSCT', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCT', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoSCA()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCA.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCA.Invoke();
        Observer.Observe('2AoSCA', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCA', 'R_/new;A_/new;Q_/new_OK;a_/y;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoSCK()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCK.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCK.Invoke();
        Observer.Observe('2AoSCK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCK', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoSCC()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCC.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCC.Invoke();
        Observer.Observe('2AoSCC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCC', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoTSC()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTSC.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTSC.Invoke();
        Observer.Observe('2AoTSC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTSC', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoTFC()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTFC.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTFC.Invoke();
        Observer.Observe('2AoTFC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTFC', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoTTC()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTTC.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTTC.Invoke();
        Observer.Observe('2AoTTC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTTC', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoTAC()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTAC.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTAC.Invoke();
        Observer.Observe('2AoTAC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTAC', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoTKC()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTKC.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTKC.Invoke();
        Observer.Observe('2AoTKC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTKC', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoTCS()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCS.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCS.Invoke();
        Observer.Observe('2AoTCS', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCS', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoTCF()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCF.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCF.Invoke();
        Observer.Observe('2AoTCF', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCF', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoTCT()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCT.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCT.Invoke();
        Observer.Observe('2AoTCT', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCT', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoTCA()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCA.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCA.Invoke();
        Observer.Observe('2AoTCA', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCA', 'R_/new;A_/new;Q_/new_OK;a_/y;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoTCK()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCK.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCK.Invoke();
        Observer.Observe('2AoTCK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCK', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoTCC()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCC.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCC.Invoke();
        Observer.Observe('2AoTCC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCC', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoSC()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSC.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSC.Invoke();
        Observer.Observe('2AoSC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSC', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_QoTC()
    // CLAIM: page BQ, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTC.
    var
        P: TestPage "NLA M BQ";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTC.Invoke();
        Observer.Observe('2AoTC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTC', 'R_/new;A_/new;Q_/new_OK;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoSSC()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSSC.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSSC.Invoke();
        Observer.Observe('2AoSSC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSSC', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoSFC()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSFC.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSFC.Invoke();
        Observer.Observe('2AoSFC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSFC', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoSTC()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSTC.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSTC.Invoke();
        Observer.Observe('2AoSTC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSTC', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoSAC()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSAC.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSAC.Invoke();
        Observer.Observe('2AoSAC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSAC', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoSKC()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSKC.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSKC.Invoke();
        Observer.Observe('2AoSKC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSKC', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoSCS()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCS.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCS.Invoke();
        Observer.Observe('2AoSCS', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCS', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoSCF()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCF.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCF.Invoke();
        Observer.Observe('2AoSCF', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCF', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoSCT()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCT.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCT.Invoke();
        Observer.Observe('2AoSCT', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCT', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoSCA()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCA.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCA.Invoke();
        Observer.Observe('2AoSCA', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCA', 'R_/new;A_/new;X_/new;a_/y;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoSCK()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCK.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCK.Invoke();
        Observer.Observe('2AoSCK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCK', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoSCC()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSCC.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSCC.Invoke();
        Observer.Observe('2AoSCC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSCC', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoTSC()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTSC.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTSC.Invoke();
        Observer.Observe('2AoTSC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTSC', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoTFC()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTFC.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTFC.Invoke();
        Observer.Observe('2AoTFC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTFC', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoTTC()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTTC.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTTC.Invoke();
        Observer.Observe('2AoTTC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTTC', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoTAC()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTAC.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTAC.Invoke();
        Observer.Observe('2AoTAC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTAC', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoTKC()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTKC.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTKC.Invoke();
        Observer.Observe('2AoTKC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTKC', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoTCS()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCS.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCS.Invoke();
        Observer.Observe('2AoTCS', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCS', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoTCF()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCF.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCF.Invoke();
        Observer.Observe('2AoTCF', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCF', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoTCT()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCT.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCT.Invoke();
        Observer.Observe('2AoTCT', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCT', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoTCA()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCA.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCA.Invoke();
        Observer.Observe('2AoTCA', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCA', 'R_/new;A_/new;X_/new;a_/y;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoTCK()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCK.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCK.Invoke();
        Observer.Observe('2AoTCK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCK', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoTCC()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTCC.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTCC.Invoke();
        Observer.Observe('2AoTCC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTCC', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoSC()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoSC.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoSC.Invoke();
        Observer.Observe('2AoSC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoSC', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_KoTC()
    // CLAIM: page BK, 3 row(s) in the view; OpenEdit, then header filter 1, action AoTC.
    var
        P: TestPage "NLA M BK";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AoTC.Invoke();
        Observer.Observe('2AoTC', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AoTC', 'R_/new;A_/new;X_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_Set_1_Read()
    // CLAIM: page X, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSet.
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSet.Invoke();
        Observer.Observe('2AXSet', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;C_;');
        Observer.Expect('2AXSet', '//0:R_;A_;a_/y;R1;R_/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_Set_1_Next()
    // CLAIM: page X, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSet, Next.
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSet.Invoke();
        Observer.Observe('2AXSet', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;C_;');
        Observer.Expect('2AXSet', '//0:R_;A_;a_/y;R1;R_/x;');
        Observer.Expect('3Next', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_Set_1_New()
    // CLAIM: page X, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSet, New().
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSet.Invoke();
        Observer.Observe('2AXSet', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;C_;');
        Observer.Expect('2AXSet', '//0:R_;A_;a_/y;R1;R_/x;');
        Observer.Expect('3New', '//0:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_Set_3_Read()
    // CLAIM: page X, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSet.
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSet.Invoke();
        Observer.Observe('2AXSet', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AXSet', '//0:R_;A_;a_/y;R1;R_/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_Set_3_Next()
    // CLAIM: page X, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSet, Next.
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSet.Invoke();
        Observer.Observe('2AXSet', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AXSet', '//0:R_;A_;a_/y;R1;R_/x;');
        Observer.Expect('3Next', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_Set_3_New()
    // CLAIM: page X, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSet, New().
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSet.Invoke();
        Observer.Observe('2AXSet', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AXSet', '//0:R_;A_;a_/y;R1;R_/x;');
        Observer.Expect('3New', '//0:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_SetUF_1_Read()
    // CLAIM: page X, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSetUF.
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetUF.Invoke();
        Observer.Observe('2AXSetUF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;C_;');
        Observer.Expect('2AXSetUF', 'K001//0:R_;A_;a_/y;R1;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_SetUF_1_Next()
    // CLAIM: page X, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSetUF, Next.
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetUF.Invoke();
        Observer.Observe('2AXSetUF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;C_;');
        Observer.Expect('2AXSetUF', 'K001//0:R_;A_;a_/y;R1;R1;R1;C1;');
        Observer.Expect('3Next', 'true,//0:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_SetUF_1_New()
    // CLAIM: page X, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSetUF, New().
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetUF.Invoke();
        Observer.Observe('2AXSetUF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;C_;');
        Observer.Expect('2AXSetUF', 'K001//0:R_;A_;a_/y;R1;R1;R1;C1;');
        Observer.Expect('3New', '//0:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_SetUF_3_Read()
    // CLAIM: page X, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSetUF.
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetUF.Invoke();
        Observer.Observe('2AXSetUF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AXSetUF', 'K001//0:R_;A_;a_/y;R1;R1-3;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_SetUF_3_Next()
    // CLAIM: page X, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSetUF, Next.
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetUF.Invoke();
        Observer.Observe('2AXSetUF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AXSetUF', 'K001//0:R_;A_;a_/y;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_SetUF_3_New()
    // CLAIM: page X, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSetUF, New().
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetUF.Invoke();
        Observer.Observe('2AXSetUF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AXSetUF', 'K001//0:R_;A_;a_/y;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3New', '//0:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_SetSave_1_Read()
    // CLAIM: page X, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSetSave.
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetSave.Invoke();
        Observer.Observe('2AXSetSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;C_;');
        Observer.Expect('2AXSetSave', '//0:R_;A_;a_/y;R1;R_/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_SetSave_1_Next()
    // CLAIM: page X, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSetSave, Next.
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetSave.Invoke();
        Observer.Observe('2AXSetSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;C_;');
        Observer.Expect('2AXSetSave', '//0:R_;A_;a_/y;R1;R_/y;');
        Observer.Expect('3Next', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_SetSave_1_New()
    // CLAIM: page X, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSetSave, New().
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetSave.Invoke();
        Observer.Observe('2AXSetSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;C_;');
        Observer.Expect('2AXSetSave', '//0:R_;A_;a_/y;R1;R_/y;');
        Observer.Expect('3New', '//0:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_SetSave_3_Read()
    // CLAIM: page X, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSetSave.
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetSave.Invoke();
        Observer.Observe('2AXSetSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AXSetSave', '//0:R_;A_;a_/y;R1;R_/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_SetSave_3_Next()
    // CLAIM: page X, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSetSave, Next.
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetSave.Invoke();
        Observer.Observe('2AXSetSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AXSetSave', '//0:R_;A_;a_/y;R1;R_/y;');
        Observer.Expect('3Next', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_SetSave_3_New()
    // CLAIM: page X, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSetSave, New().
    var
        P: TestPage "NLA M X";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetSave.Invoke();
        Observer.Observe('2AXSetSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2AXSetSave', '//0:R_;A_;a_/y;R1;R_/y;');
        Observer.Expect('3New', '//0:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSet_1_Read()
    // CLAIM: page XN, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSet.
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSet.Invoke();
        Observer.Observe('2AXSet', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2AXSet', '/y/4:R_/new;A_/new;a_/y;R_/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSet_1_Next()
    // CLAIM: page XN, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSet, Next.
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSet.Invoke();
        Observer.Observe('2AXSet', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2AXSet', '/y/4:R_/new;A_/new;a_/y;R_/y;');
        Observer.Expect('3Next', 'true,/new/4:W1_K001;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSet_1_New()
    // CLAIM: page XN, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSet, New().
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSet.Invoke();
        Observer.Observe('2AXSet', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2AXSet', '/y/4:R_/new;A_/new;a_/y;R_/y;');
        Observer.Expect('3New', '/new/4:W1_K001;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSet_3_Read()
    // CLAIM: page XN, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSet.
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSet.Invoke();
        Observer.Observe('2AXSet', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AXSet', '/y/4:R_/new;A_/new;a_/y;R_/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSet_3_Next()
    // CLAIM: page XN, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSet, Next.
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSet.Invoke();
        Observer.Observe('2AXSet', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AXSet', '/y/4:R_/new;A_/new;a_/y;R_/y;');
        Observer.Expect('3Next', 'true,/new/4:W1_K003;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSet_3_New()
    // CLAIM: page XN, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSet, New().
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSet.Invoke();
        Observer.Observe('2AXSet', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AXSet', '/y/4:R_/new;A_/new;a_/y;R_/y;');
        Observer.Expect('3New', '/new/4:W1_K003;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSetUF_1_Read()
    // CLAIM: page XN, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSetUF.
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetUF.Invoke();
        Observer.Observe('2AXSetUF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2AXSetUF', '/x/4:R_/new;A_/new;a_/y;R_/y;R_/x;R1;R_/x;R_/x;C_/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSetUF_1_Next()
    // CLAIM: page XN, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSetUF, Next.
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetUF.Invoke();
        Observer.Observe('2AXSetUF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2AXSetUF', '/x/4:R_/new;A_/new;a_/y;R_/y;R_/x;R1;R_/x;R_/x;C_/x;');
        Observer.Expect('3Next', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSetUF_1_New()
    // CLAIM: page XN, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSetUF, New().
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetUF.Invoke();
        Observer.Observe('2AXSetUF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2AXSetUF', '/x/4:R_/new;A_/new;a_/y;R_/y;R_/x;R1;R_/x;R_/x;C_/x;');
        Observer.Expect('3New', '/new/4:W1_K001;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSetUF_3_Read()
    // CLAIM: page XN, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSetUF.
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetUF.Invoke();
        Observer.Observe('2AXSetUF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AXSetUF', '/x/4:R_/new;A_/new;a_/y;R_/y;R_/x;R1-3;R_/x;R_/x;C_/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSetUF_3_Next()
    // CLAIM: page XN, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSetUF, Next.
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetUF.Invoke();
        Observer.Observe('2AXSetUF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AXSetUF', '/x/4:R_/new;A_/new;a_/y;R_/y;R_/x;R1-3;R_/x;R_/x;C_/x;');
        Observer.Expect('3Next', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSetUF_3_New()
    // CLAIM: page XN, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSetUF, New().
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetUF.Invoke();
        Observer.Observe('2AXSetUF', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AXSetUF', '/x/4:R_/new;A_/new;a_/y;R_/y;R_/x;R1-3;R_/x;R_/x;C_/x;');
        Observer.Expect('3New', '/new/4:W1_K003;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSetSave_1_Read()
    // CLAIM: page XN, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSetSave.
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetSave.Invoke();
        Observer.Observe('2AXSetSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2AXSetSave', '/y/4:R_/new;A_/new;a_/y;R_/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSetSave_1_Next()
    // CLAIM: page XN, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSetSave, Next.
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetSave.Invoke();
        Observer.Observe('2AXSetSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2AXSetSave', '/y/4:R_/new;A_/new;a_/y;R_/y;');
        Observer.Expect('3Next', 'true,/new/4:W1_K001;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSetSave_1_New()
    // CLAIM: page XN, 1 row(s) in the view; OpenEdit, then header filter 1, action AXSetSave, New().
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetSave.Invoke();
        Observer.Observe('2AXSetSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2AXSetSave', '/y/4:R_/new;A_/new;a_/y;R_/y;');
        Observer.Expect('3New', '/new/4:W1_K001;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSetSave_3_Read()
    // CLAIM: page XN, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSetSave.
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetSave.Invoke();
        Observer.Observe('2AXSetSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AXSetSave', '/y/4:R_/new;A_/new;a_/y;R_/y;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSetSave_3_Next()
    // CLAIM: page XN, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSetSave, Next.
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetSave.Invoke();
        Observer.Observe('2AXSetSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AXSetSave', '/y/4:R_/new;A_/new;a_/y;R_/y;');
        Observer.Expect('3Next', 'true,/new/4:W1_K003;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure x_NSetSave_3_New()
    // CLAIM: page XN, 3 row(s) in the view; OpenEdit, then header filter 1, action AXSetSave, New().
    var
        P: TestPage "NLA M XN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.AXSetSave.Invoke();
        Observer.Observe('2AXSetSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2AXSetSave', '/y/4:R_/new;A_/new;a_/y;R_/y;');
        Observer.Expect('3New', '/new/4:W1_K003;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/1/y/4');
        Observer.Verify();
    end;
}
