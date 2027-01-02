// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// New() of the TestPage on the new line, after a typed key, a typed Note or nothing, then Close, OK or New(). written = number of
//   page triggers that ran (R, C, W, I = OnInsertRecord, M = OnModifyRecord, D = OnDeleteRecord), stored in table "NLA Write".
// Observed after each step: NoCtl/NoteCtl/KindCtl:triggers that ran (O = OnOpenPage, V/v = header validate, R/C = OnAfterGetRecord/CurrRecord,
//   W = OnNewRecord, A/a = start/end of the action, I = OnInsert, S = subscriber, E = table extension, R1-3 = rows 1 to 3 in turn);
//   db = row count;rows that were not seeded as No/Batch/Note/Kind.
// Fixtures: ListHeaderFilterNewLineReviewObjects.al, and "NLA Row" and "NLA Log" in ...ActionObjects.al.
// Measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27-29

codeunit 80174 "NLA New Call Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NLA Log";

    local procedure Initialize()
    var
        RowPlain: Record "NLA Row";
        WriteLog: Record "NLA Write";
    begin
        RowPlain.DeleteAll();
        WriteLog.DeleteAll();
        Log.Start();
        Observer.Discard();
    end;

    local procedure Written(): Text
    var
        WriteLog: Record "NLA Write";
    begin
        exit(Format(WriteLog.Count()));
    end;

    [Test]
    procedure d_DAll_1_Key_Close()
    // CLAIM: page DAll, 1 row(s) in the view; OpenEdit, then header filter 1, NoCtl := K001A, New().
    var
        P: TestPage "NLA R DAll";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('2type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Observe('written', Written());
        Observer.Expect('open', '//0:O;W_;C_;W_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;W_;C_;');
        Observer.Expect('2type', 'K001A//0:');
        Observer.Expect('3New', '//0:I_K001A;W_;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;K001A/1//0');
        Observer.Expect('written', '12');
        Observer.Verify();
    end;

    [Test]
    procedure d_DAll_1_Key_OK()
    // CLAIM: page DAll, 1 row(s) in the view; OpenEdit, then header filter 1, NoCtl := K001A, New(), OK.
    var
        P: TestPage "NLA R DAll";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('2type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('4OK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Observe('written', Written());
        Observer.Expect('open', '//0:O;W_;C_;W_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;W_;C_;');
        Observer.Expect('2type', 'K001A//0:');
        Observer.Expect('3New', '//0:I_K001A;W_;C_;');
        Observer.Expect('4OK', '');
        Observer.Expect('db', '2;K001A/1//0');
        Observer.Expect('written', '12');
        Observer.Verify();
    end;

    [Test]
    procedure d_DAll_1_Key_New()
    // CLAIM: page DAll, 1 row(s) in the view; OpenEdit, then header filter 1, NoCtl := K001A, New(), New().
    var
        P: TestPage "NLA R DAll";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('2type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('4New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Observe('written', Written());
        Observer.Expect('open', '//0:O;W_;C_;W_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;W_;C_;');
        Observer.Expect('2type', 'K001A//0:');
        Observer.Expect('3New', '//0:I_K001A;W_;C_;');
        Observer.Expect('4New', '//0:W_;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;K001A/1//0');
        Observer.Expect('written', '14');
        Observer.Verify();
    end;

    [Test]
    procedure d_DAll_1_Nothing_Close()
    // CLAIM: page DAll, 1 row(s) in the view; OpenEdit, then header filter 1, New().
    var
        P: TestPage "NLA R DAll";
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
        Observer.Observe('written', Written());
        Observer.Expect('open', '//0:O;W_;C_;W_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;W_;C_;');
        Observer.Expect('2New', '//0:W_;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Expect('written', '11');
        Observer.Verify();
    end;

    [Test]
    procedure d_DAll_1_Nothing_New()
    // CLAIM: page DAll, 1 row(s) in the view; OpenEdit, then header filter 1, New(), New().
    var
        P: TestPage "NLA R DAll";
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
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Observe('written', Written());
        Observer.Expect('open', '//0:O;W_;C_;W_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;W_;C_;');
        Observer.Expect('2New', '//0:W_;C_;');
        Observer.Expect('3New', '//0:W_;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Expect('written', '13');
        Observer.Verify();
    end;

    [Test]
    procedure d_DAll_1_Note_Close()
    // CLAIM: page DAll, 1 row(s) in the view; OpenEdit, then header filter 1, NoteCtl := t, New().
    var
        P: TestPage "NLA R DAll";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoteCtl.SetValue('t');
        Observer.Observe('2type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Observe('written', Written());
        Observer.Expect('open', '//0:O;W_;C_;W_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1;R1;C1;W_;C_;');
        Observer.Expect('2type', '/t/0:');
        Observer.Expect('3New', '//0:I_;W_;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/1/t/0');
        Observer.Expect('written', '12');
        Observer.Verify();
    end;

    [Test]
    procedure d_D0_4_Key_Close()
    // CLAIM: page D0, 4 row(s) in the view; OpenEdit, then header filter 1, NoCtl := K001A, New().
    var
        P: TestPage "NLA R D0";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 4);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('2type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Observe('written', Written());
        Observer.Expect('open', '//0:O;');
        Observer.Expect('1f1', '//0:V;v;');
        Observer.Expect('2type', 'K001A//0:');
        Observer.Expect('3New', '//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '5;K001A/0//0');
        Observer.Expect('written', '0');
        Observer.Verify();
    end;

    [Test]
    procedure d_DI_21_Key_OK()
    // CLAIM: page DI, 21 row(s) in the view; OpenEdit, then header filter 1, NoCtl := K001A, New(), OK.
    var
        P: TestPage "NLA R DI";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('2type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('4OK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Observe('written', Written());
        Observer.Expect('open', '//0:O;');
        Observer.Expect('1f1', '//0:V;v;');
        Observer.Expect('2type', 'K001A//0:');
        Observer.Expect('3New', '//0:I_K001A;');
        Observer.Expect('4OK', '');
        Observer.Expect('db', '22;K001A/0//0');
        Observer.Expect('written', '1');
        Observer.Verify();
    end;

    [Test]
    procedure d_DDel_4_Key_Close()
    // CLAIM: page DDel, 4 row(s) in the view; OpenEdit, then header filter 1, NoCtl := K001A, New().
    var
        P: TestPage "NLA R DDel";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 4);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('2type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Observe('written', Written());
        Observer.Expect('open', '//0:O;W_;C_;W_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-4;R1;R1;C1;W_;C_;');
        Observer.Expect('2type', 'K001A//0:');
        Observer.Expect('3New', '//0:I_K001A;W_;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '5;K001A/1//0');
        Observer.Expect('written', '16');
        Observer.Verify();
    end;

    [Test]
    procedure d_DDel_4_Key_New()
    // CLAIM: page DDel, 4 row(s) in the view; OpenEdit, then header filter 1, NoCtl := K001A, New(), New().
    var
        P: TestPage "NLA R DDel";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 4);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.NoCtl.SetValue('K001A');
        Observer.Observe('2type', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('4New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Observe('written', Written());
        Observer.Expect('open', '//0:O;W_;C_;W_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-4;R1;R1;C1;W_;C_;');
        Observer.Expect('2type', 'K001A//0:');
        Observer.Expect('3New', '//0:I_K001A;W_;C_;');
        Observer.Expect('4New', '//0:W_;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '5;K001A/1//0');
        Observer.Expect('written', '18');
        Observer.Verify();
    end;

    [Test]
    procedure d_DDel_4_Nothing_New()
    // CLAIM: page DDel, 4 row(s) in the view; OpenEdit, then header filter 1, New(), New().
    var
        P: TestPage "NLA R DDel";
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
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Observe('written', Written());
        Observer.Expect('open', '//0:O;W_;C_;W_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-4;R1;R1;C1;W_;C_;');
        Observer.Expect('2New', '//0:W_;C_;');
        Observer.Expect('3New', '//0:W_;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4');
        Observer.Expect('written', '17');
        Observer.Verify();
    end;
}
