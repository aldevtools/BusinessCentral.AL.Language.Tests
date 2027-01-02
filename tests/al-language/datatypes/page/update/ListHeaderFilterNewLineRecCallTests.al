// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// A record call in an action (FindFirst, FindLast, Get, Next, SetPosition and Find), with and without CurrPage.Update(false).
//   Fixtures: ListHeaderFilterNewLineActionObjects.al.
// Each test: OpenEdit on a view without rows, header filter 1 (the List then shows its new, empty line below 40 rows), the steps of its
//   name, then the close. Observed after each step: NoCtl/NoteCtl:triggers that ran (R, C, W = OnAfterGetRecord, OnAfterGetCurrRecord,
//   OnNewRecord; A/a = start/end of the action; R1-20 = rows 1 to 20 in turn); db = row count;stored rows No/Batch/Note/Kind.
//   Page names: P/V/O/M = plain, view filter, view and OnOpenPage filter, marked rows; E = with OnNewRecord. N = no row triggers,
//   R, C, B = OnAfterGetRecord, OnAfterGetCurrRecord, both.
// Measured on BC 28.5, two runs with equal results.
// BC versions: 27-29

codeunit 80124 "NLA RecCall Tests"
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
    procedure c_PN_3_First_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MFirst.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MFirst.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', 'K001/:A_;a1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PN_3_Last_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MLast.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MLast.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', 'K003/:A_;a3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PN_3_Get3_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MGet3.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MGet3.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', 'K002/:A_;a2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PN_3_Next_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MNext.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MNext.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', 'K001/:A_;a1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PN_3_Prev_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MPrev.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPrev.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', '/:A_;a_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PN_3_PrevU_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MPrevU.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPrevU.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', '/:A_;a_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PN_3_Pos3_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MPos3.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPos3.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', 'K002/:A_;a2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_1_First_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:MFirst.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MFirst.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_1_FirstU_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:MFirstU.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MFirstU.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_1_Last_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:MLast.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MLast.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_1_LastU_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:MLastU.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MLastU.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_1_Get1_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:MGet1.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MGet1.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_1_Get1U_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:MGet1U.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MGet1U.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_1_Next_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:MNext.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MNext.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_1_NextU_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:MNextU.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MNextU.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_1_Prev_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:MPrev.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPrev.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_;R1;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_1_PrevU_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:MPrevU.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPrevU.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_;R1;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_1_Pos1_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:MPos1.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPos1.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_1_Pos1U_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:MPos1U.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPos1U.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_First_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MFirst.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MFirst.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1-3;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_First_New()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MFirst, New.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MFirst.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_First_OK()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MFirst, OK.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MFirst.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1-3;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_FirstU_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MFirstU.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MFirstU.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1-3;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_Last_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MLast.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MLast.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K003/:R_;A_;a3;R3;R3-1;R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_LastU_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MLastU.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MLastU.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K003/:R_;A_;a3;R3;R3-1;R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_Get3_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MGet3.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MGet3.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K002/:R_;A_;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_Get3U_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MGet3U.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MGet3U.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K002/:R_;A_;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_Next_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MNext.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MNext.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1-3;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_NextU_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MNextU.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MNextU.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a1;R1;R1-3;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_Prev_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MPrev.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPrev.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_;R1;R1-3;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_Prev_New()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MPrev, New.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPrev.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_;R1;R1-3;R1;R1;C1;C_;');
        Observer.Expect('3New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_Prev_OK()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MPrev, OK.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPrev.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_;R1;R1-3;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_PrevU_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MPrevU.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPrevU.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_;R1;R1-3;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_Pos3_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MPos3.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPos3.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K002/:R_;A_;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_3_Pos3U_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:MPos3U.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPos3U.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K002/:R_;A_;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_45_First_Read()
    // CLAIM: page PB, 45 rows in the view; OpenEdit on a view without rows, then 1, act:MFirst.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MFirst.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'K001/:R1;A1;a1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_45_FirstU_Read()
    // CLAIM: page PB, 45 rows in the view; OpenEdit on a view without rows, then 1, act:MFirstU.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MFirstU.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'K001/:R1;A1;a1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_45_Last_Read()
    // CLAIM: page PB, 45 rows in the view; OpenEdit on a view without rows, then 1, act:MLast.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MLast.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'K045/:R1;A1;a45;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_45_LastU_Read()
    // CLAIM: page PB, 45 rows in the view; OpenEdit on a view without rows, then 1, act:MLastU.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MLastU.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'K045/:R1;A1;a45;R45;R45-5;R45;R45;C45;R45-25;R45;R25-5;R45;R5-1;R45;R45;C45;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_45_Get45_Read()
    // CLAIM: page PB, 45 rows in the view; OpenEdit on a view without rows, then 1, act:MGet45.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MGet45.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'K023/:R1;A1;a23;R23;R23-42;R23-3;R23;R23;C23;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_45_Get45U_Read()
    // CLAIM: page PB, 45 rows in the view; OpenEdit on a view without rows, then 1, act:MGet45U.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MGet45U.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'K023/:R1;A1;a23;R23;R23-42;R23-3;R23;R23;C23;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_45_Next_Read()
    // CLAIM: page PB, 45 rows in the view; OpenEdit on a view without rows, then 1, act:MNext.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MNext.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'K002/:R1;A1;a2;R2;R2-21;R2-1;R2;R21-41;R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_45_NextU_Read()
    // CLAIM: page PB, 45 rows in the view; OpenEdit on a view without rows, then 1, act:MNextU.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MNextU.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'K002/:R1;A1;a2;R2;R2-21;R2-1;R2;R21-41;R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_45_Prev_Read()
    // CLAIM: page PB, 45 rows in the view; OpenEdit on a view without rows, then 1, act:MPrev.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPrev.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'K001/:R1;A1;a1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_45_PrevU_Read()
    // CLAIM: page PB, 45 rows in the view; OpenEdit on a view without rows, then 1, act:MPrevU.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPrevU.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'K001/:R1;A1;a1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_45_Pos45_Read()
    // CLAIM: page PB, 45 rows in the view; OpenEdit on a view without rows, then 1, act:MPos45.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPos45.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'K023/:R1;A1;a23;R23;R23-42;R23-3;R23;R23;C23;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;

    [Test]
    procedure c_PB_45_Pos45U_Read()
    // CLAIM: page PB, 45 rows in the view; OpenEdit on a view without rows, then 1, act:MPos45U.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.MPos45U.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2act', 'K023/:R1;A1;a23;R23;R23-42;R23-3;R23;R23;C23;');
        Observer.Expect('end', '');
        Observer.Expect('db', '45');
        Observer.Verify();
    end;
}
