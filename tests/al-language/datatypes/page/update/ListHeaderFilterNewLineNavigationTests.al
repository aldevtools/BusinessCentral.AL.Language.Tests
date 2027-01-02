// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// New, Previous and Last on a List whose page has OnNewRecord.
//   Fixtures: ListHeaderFilterNewLineActionObjects.al.
// Each test: OpenEdit on a view without rows, header filter 1 (the List then shows its new, empty line below 40 rows), the steps of its
//   name, then the close. Observed after each step: NoCtl/NoteCtl:triggers that ran (R, C, W = OnAfterGetRecord, OnAfterGetCurrRecord,
//   OnNewRecord; A/a = start/end of the action; R1-20 = rows 1 to 20 in turn); db = row count;stored rows No/Batch/Note/Kind.
//   Page names: P/V/O/M = plain, view filter, view and OnOpenPage filter, marked rows; E = with OnNewRecord. N = no row triggers,
//   R, C, B = OnAfterGetRecord, OnAfterGetCurrRecord, both.
// Measured on BC 28.5, two runs with equal results.
// BC versions: 27-29

codeunit 80128 "NLA Navigation Tests"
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
    procedure e_EC_3_New()
    // CLAIM: page EC, 3 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA EC";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;C1;W1_K003;C_/new;');
        Observer.Expect('2New', '/new:W1_K003;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure e_EC_3_Previous()
    // CLAIM: page EC, 3 rows in the view; OpenEdit on a view without rows, then 1, Previous.
    var
        P: TestPage "NLA EC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('2Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;C1;W1_K003;C_/new;');
        Observer.Expect('2Previous', 'true,K003/:C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure e_EC_3_Last()
    // CLAIM: page EC, 3 rows in the view; OpenEdit on a view without rows, then 1, Last.
    var
        P: TestPage "NLA EC";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;C1;W1_K003;C_/new;');
        Observer.Expect('2Last', 'true,K003/:W1_K003;C_/new;W1_K003;C_/new;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure e_EB_1_New()
    // CLAIM: page EB, 1 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA EB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2New', '/new:W1_K001;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure e_EB_1_Previous()
    // CLAIM: page EB, 1 rows in the view; OpenEdit on a view without rows, then 1, Previous.
    var
        P: TestPage "NLA EB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('2Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2Previous', 'true,K001/:R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure e_EB_1_Last()
    // CLAIM: page EB, 1 rows in the view; OpenEdit on a view without rows, then 1, Last.
    var
        P: TestPage "NLA EB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1;R1;C1;W1_K001;C_/new;');
        Observer.Expect('2Last', 'true,K001/:W1_K001;C_/new;W1_K001;C_/new;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure e_EB_3_New()
    // CLAIM: page EB, 3 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA EB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('2New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2New', '/new:W1_K003;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure e_EB_3_Previous()
    // CLAIM: page EB, 3 rows in the view; OpenEdit on a view without rows, then 1, Previous.
    var
        P: TestPage "NLA EB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('2Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2Previous', 'true,K003/:R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure e_EB_3_Last()
    // CLAIM: page EB, 3 rows in the view; OpenEdit on a view without rows, then 1, Last.
    var
        P: TestPage "NLA EB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2Last', 'true,K003/:W1_K003;C_/new;W1_K003;C_/new;R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure e_EB_21_New()
    // CLAIM: page EB, 21 rows in the view; OpenEdit on a view without rows, then 1, New.
    var
        P: TestPage "NLA EB";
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
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-20;R1;R20-21;R1;R1;C1;W1_K021;C_/new;');
        Observer.Expect('2New', '/new:W1_K021;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure e_EB_21_Previous()
    // CLAIM: page EB, 21 rows in the view; OpenEdit on a view without rows, then 1, Previous.
    var
        P: TestPage "NLA EB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('2Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-20;R1;R20-21;R1;R1;C1;W1_K021;C_/new;');
        Observer.Expect('2Previous', 'true,K021/:R21;R21;C21;');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;

    [Test]
    procedure e_EB_21_Last()
    // CLAIM: page EB, 21 rows in the view; OpenEdit on a view without rows, then 1, Last.
    var
        P: TestPage "NLA EB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-20;R1;R20-21;R1;R1;C1;W1_K021;C_/new;');
        Observer.Expect('2Last', 'true,K021/:W1_K021;C_/new;W1_K021;C_/new;R21;R21;C21;');
        Observer.Expect('end', '');
        Observer.Expect('db', '21');
        Observer.Verify();
    end;
}
