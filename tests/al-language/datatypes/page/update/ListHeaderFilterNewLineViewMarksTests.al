// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// The same header filter on a SourceTableView filter, plus an OnOpenPage filter, and on MarkedOnly rows.
//   Fixtures: ListHeaderFilterNewLineActionObjects.al.
// Each test: OpenEdit on a view without rows, header filter 1 (the List then shows its new, empty line below 40 rows), the steps of its
//   name, then the close. Observed after each step: NoCtl/NoteCtl:triggers that ran (R, C, W = OnAfterGetRecord, OnAfterGetCurrRecord,
//   OnNewRecord; A/a = start/end of the action; R1-20 = rows 1 to 20 in turn); db = row count;stored rows No/Batch/Note/Kind.
//   Page names: P/V/O/M = plain, view filter, view and OnOpenPage filter, marked rows; E = with OnNewRecord. N = no row triggers,
//   R, C, B = OnAfterGetRecord, OnAfterGetCurrRecord, both.
// Measured on BC 28.5, two runs with equal results.
// BC versions: 27-29

codeunit 80126 "NLA ViewMarks Tests"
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
    procedure b_VN_3_Read()
    // CLAIM: page VN, 3 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA VN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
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
        Observer.Expect('db', '5');
        Observer.Verify();
    end;

    [Test]
    procedure b_VB_1_Read()
    // CLAIM: page VB, 1 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA VB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure b_VB_1_Next()
    // CLAIM: page VB, 1 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA VB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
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
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure b_VB_1_Second()
    // CLAIM: page VB, 1 rows in the view; OpenEdit on a view without rows, then 1, 2.
    var
        P: TestPage "NLA VB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Rows(2, 201, 203);
        Log.Seed('K200', 2, 200, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('2f2', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2f2', '/:V;v;R201-203;R201;R201;C201;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '7');
        Observer.Verify();
    end;

    [Test]
    procedure b_VB_3_Read()
    // CLAIM: page VB, 3 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA VB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '5');
        Observer.Verify();
    end;

    [Test]
    procedure b_VB_3_New()
    // CLAIM: page VB, 3 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA VB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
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
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '5');
        Observer.Verify();
    end;

    [Test]
    procedure b_VB_3_Next()
    // CLAIM: page VB, 3 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA VB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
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
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '5');
        Observer.Verify();
    end;

    [Test]
    procedure b_VB_3_Second()
    // CLAIM: page VB, 3 rows in the view; OpenEdit on a view without rows, then 1, 2.
    var
        P: TestPage "NLA VB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Rows(2, 201, 203);
        Log.Seed('K200', 2, 200, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('2f2', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2f2', '/:V;v;R201-203;R201;R201;C201;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '9');
        Observer.Verify();
    end;

    [Test]
    procedure b_VB_45_Read()
    // CLAIM: page VB, 45 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA VB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '47');
        Observer.Verify();
    end;

    [Test]
    procedure b_VB_45_Next()
    // CLAIM: page VB, 45 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA VB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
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
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '47');
        Observer.Verify();
    end;

    [Test]
    procedure b_VB_45_Second()
    // CLAIM: page VB, 45 rows in the view; OpenEdit on a view without rows, then 1, 2.
    var
        P: TestPage "NLA VB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Rows(2, 201, 203);
        Log.Seed('K200', 2, 200, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('2f2', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2f2', 'K201/:V;v;R201-203;R201;R201;C201;');
        Observer.Expect('end', '');
        Observer.Expect('db', '51');
        Observer.Verify();
    end;

    [Test]
    procedure b_ON_3_Read()
    // CLAIM: page ON, 3 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA ON";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Seed('K800', 1, 0, 0);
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
        Observer.Expect('db', '6');
        Observer.Verify();
    end;

    [Test]
    procedure b_OB_1_Read()
    // CLAIM: page OB, 1 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA OB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Seed('K800', 1, 0, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4');
        Observer.Verify();
    end;

    [Test]
    procedure b_OB_1_Next()
    // CLAIM: page OB, 1 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA OB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Seed('K800', 1, 0, 0);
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
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4');
        Observer.Verify();
    end;

    [Test]
    procedure b_OB_1_Second()
    // CLAIM: page OB, 1 rows in the view; OpenEdit on a view without rows, then 1, 2.
    var
        P: TestPage "NLA OB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Seed('K800', 1, 0, 0);
        Log.Rows(2, 201, 203);
        Log.Seed('K200', 2, 200, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('2f2', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2f2', '/:V;v;R201-203;R201;R201;C201;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '8');
        Observer.Verify();
    end;

    [Test]
    procedure b_OB_3_Read()
    // CLAIM: page OB, 3 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA OB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Seed('K800', 1, 0, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '6');
        Observer.Verify();
    end;

    [Test]
    procedure b_OB_3_New()
    // CLAIM: page OB, 3 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA OB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Seed('K800', 1, 0, 0);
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
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '6');
        Observer.Verify();
    end;

    [Test]
    procedure b_OB_3_Next()
    // CLAIM: page OB, 3 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA OB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Seed('K800', 1, 0, 0);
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
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '6');
        Observer.Verify();
    end;

    [Test]
    procedure b_OB_3_Second()
    // CLAIM: page OB, 3 rows in the view; OpenEdit on a view without rows, then 1, 2.
    var
        P: TestPage "NLA OB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Seed('K800', 1, 0, 0);
        Log.Rows(2, 201, 203);
        Log.Seed('K200', 2, 200, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('2f2', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2f2', '/:V;v;R201-203;R201;R201;C201;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '10');
        Observer.Verify();
    end;

    [Test]
    procedure b_OB_45_Read()
    // CLAIM: page OB, 45 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA OB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Seed('K800', 1, 0, 0);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '48');
        Observer.Verify();
    end;

    [Test]
    procedure b_OB_45_Next()
    // CLAIM: page OB, 45 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA OB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Seed('K800', 1, 0, 0);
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
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '48');
        Observer.Verify();
    end;

    [Test]
    procedure b_OB_45_Second()
    // CLAIM: page OB, 45 rows in the view; OpenEdit on a view without rows, then 1, 2.
    var
        P: TestPage "NLA OB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Seed('K800', 1, 0, 0);
        Log.Rows(2, 201, 203);
        Log.Seed('K200', 2, 200, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('2f2', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2f2', 'K201/:V;v;R201-203;R201;R201;C201;');
        Observer.Expect('end', '');
        Observer.Expect('db', '52');
        Observer.Verify();
    end;

    [Test]
    procedure b_MN_3_Read()
    // CLAIM: page MN, 3 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA MN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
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
        Observer.Expect('db', '5');
        Observer.Verify();
    end;

    [Test]
    procedure b_MB_1_Read()
    // CLAIM: page MB, 1 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA MB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure b_MB_1_Next()
    // CLAIM: page MB, 1 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA MB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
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
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure b_MB_1_Second()
    // CLAIM: page MB, 1 rows in the view; OpenEdit on a view without rows, then 1, 2.
    var
        P: TestPage "NLA MB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Rows(2, 201, 203);
        Log.Seed('K200', 2, 200, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('2f2', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2f2', '/:V;v;R201-203;R201;R201;C201;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '7');
        Observer.Verify();
    end;

    [Test]
    procedure b_MB_3_Read()
    // CLAIM: page MB, 3 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA MB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '5');
        Observer.Verify();
    end;

    [Test]
    procedure b_MB_3_New()
    // CLAIM: page MB, 3 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA MB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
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
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '5');
        Observer.Verify();
    end;

    [Test]
    procedure b_MB_3_Next()
    // CLAIM: page MB, 3 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA MB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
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
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '5');
        Observer.Verify();
    end;

    [Test]
    procedure b_MB_3_Second()
    // CLAIM: page MB, 3 rows in the view; OpenEdit on a view without rows, then 1, 2.
    var
        P: TestPage "NLA MB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Rows(2, 201, 203);
        Log.Seed('K200', 2, 200, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('2f2', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2f2', '/:V;v;R201-203;R201;R201;C201;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '9');
        Observer.Verify();
    end;

    [Test]
    procedure b_MB_45_Read()
    // CLAIM: page MB, 45 rows in the view; OpenEdit on a view without rows, then 1.
    var
        P: TestPage "NLA MB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '47');
        Observer.Verify();
    end;

    [Test]
    procedure b_MB_45_Next()
    // CLAIM: page MB, 45 rows in the view; OpenEdit on a view without rows, then 1, Next.
    var
        P: TestPage "NLA MB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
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
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '47');
        Observer.Verify();
    end;

    [Test]
    procedure b_MB_45_Second()
    // CLAIM: page MB, 45 rows in the view; OpenEdit on a view without rows, then 1, 2.
    var
        P: TestPage "NLA MB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        Log.Seed('K000', 1, 1, 1);
        Log.Seed('K900', 1, 900, 1);
        Log.Rows(2, 201, 203);
        Log.Seed('K200', 2, 200, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('2f2', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2f2', 'K201/:V;v;R201-203;R201;R201;C201;');
        Observer.Expect('end', '');
        Observer.Expect('db', '51');
        Observer.Verify();
    end;
}
