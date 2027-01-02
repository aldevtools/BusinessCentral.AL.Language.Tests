// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// The row count of the view (10, 19, 20, 21).
//   Fixtures: ListHeaderFilterNewLineActionObjects.al.
// Each test: OpenEdit on a view without rows, header filter 1 (the List then shows its new, empty line below 40 rows), the steps of its
//   name, then the close. Observed after each step: NoCtl/NoteCtl:triggers that ran (R, C, W = OnAfterGetRecord, OnAfterGetCurrRecord,
//   OnNewRecord; A/a = start/end of the action; R1-20 = rows 1 to 20 in turn); db = row count;stored rows No/Batch/Note/Kind.
//   Page names: P/V/O/M = plain, view filter, view and OnOpenPage filter, marked rows; E = with OnNewRecord. N = no row triggers,
//   R, C, B = OnAfterGetRecord, OnAfterGetCurrRecord, both.
// Measured on BC 28.5, two runs with equal results.
// BC versions: 27-29

codeunit 80127 "NLA RowCount Tests"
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
    procedure a_PN_10_Read()
    // CLAIM: page PN, 10 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 10);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('end', '');
        Observer.Expect('db', '10');
        Observer.Verify();
    end;

    [Test]
    procedure a_PN_19_Read()
    // CLAIM: page PN, 19 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 19);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('end', '');
        Observer.Expect('db', '19');
        Observer.Verify();
    end;

    [Test]
    procedure a_PN_20_Read()
    // CLAIM: page PN, 20 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('end', '');
        Observer.Expect('db', '20');
        Observer.Verify();
    end;

    [Test]
    procedure a_PN_21_Read()
    // CLAIM: page PN, 21 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure a_PR_20_New()
    // CLAIM: page PR, 20 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA PR";
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;R1-20;R1;');
        Observer.Expect('2New', '/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '20');
        Observer.Verify();
    end;

    [Test]
    procedure a_PR_20_Next()
    // CLAIM: page PR, 20 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA PR";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;R1-20;R1;');
        Observer.Expect('2Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '20');
        Observer.Verify();
    end;

    [Test]
    procedure a_PR_21_OK()
    // CLAIM: page PR, 21 rows in the view; OpenEdit on a view without rows, then 1, OK.
    var
        P: TestPage "NLA PR";
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;R1-20;R1;R20-21;');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure a_PR_21_New()
    // CLAIM: page PR, 21 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA PR";
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;R1-20;R1;R20-21;');
        Observer.Expect('2New', '/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure a_PR_21_Next()
    // CLAIM: page PR, 21 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA PR";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;R1-20;R1;R20-21;');
        Observer.Expect('2Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure a_PC_20_New()
    // CLAIM: page PC, 20 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA PC";
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;C1;C_;');
        Observer.Expect('2New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '20');
        Observer.Verify();
    end;

    [Test]
    procedure a_PC_20_Next()
    // CLAIM: page PC, 20 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA PC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;C1;C_;');
        Observer.Expect('2Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '20');
        Observer.Verify();
    end;

    [Test]
    procedure a_PC_21_OK()
    // CLAIM: page PC, 21 rows in the view; OpenEdit on a view without rows, then 1, OK.
    var
        P: TestPage "NLA PC";
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure a_PC_21_New()
    // CLAIM: page PC, 21 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA PC";
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;C1;C_;');
        Observer.Expect('2New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure a_PC_21_Next()
    // CLAIM: page PC, 21 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA PC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;C1;C_;');
        Observer.Expect('2Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_10_Read()
    // CLAIM: page PB, 10 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 10);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-10;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '10');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_10_OK()
    // CLAIM: page PB, 10 rows in the view; OpenEdit on a view without rows, then 1, OK.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 10);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-10;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '10');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_10_New()
    // CLAIM: page PB, 10 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 10);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-10;R1;R1;C1;C_;');
        Observer.Expect('2New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '10');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_10_Next()
    // CLAIM: page PB, 10 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 10);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-10;R1;R1;C1;C_;');
        Observer.Expect('2Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '10');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_19_Read()
    // CLAIM: page PB, 19 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 19);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-19;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '19');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_19_New()
    // CLAIM: page PB, 19 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 19);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-19;R1;R1;C1;C_;');
        Observer.Expect('2New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '19');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_19_Next()
    // CLAIM: page PB, 19 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 19);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-19;R1;R1;C1;C_;');
        Observer.Expect('2Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '19');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_20_Read()
    // CLAIM: page PB, 20 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-20;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '20');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_20_New()
    // CLAIM: page PB, 20 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-20;R1;R1;C1;C_;');
        Observer.Expect('2New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '20');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_20_Next()
    // CLAIM: page PB, 20 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-20;R1;R1;C1;C_;');
        Observer.Expect('2Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '20');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_21_Read()
    // CLAIM: page PB, 21 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-20;R1;R20-21;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_21_OK()
    // CLAIM: page PB, 21 rows in the view; OpenEdit on a view without rows, then 1, OK.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-20;R1;R20-21;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_21_New()
    // CLAIM: page PB, 21 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-20;R1;R20-21;R1;R1;C1;C_;');
        Observer.Expect('2New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_21_Next()
    // CLAIM: page PB, 21 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-20;R1;R20-21;R1;R1;C1;C_;');
        Observer.Expect('2Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;
}
