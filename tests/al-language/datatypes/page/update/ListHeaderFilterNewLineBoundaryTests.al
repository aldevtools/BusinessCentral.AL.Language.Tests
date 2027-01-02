// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// The boundary of the new line between 39 and 40 rows of an ascending List: after a header filter the List stands on a new, empty
//   line when the filtered view has 39 rows or fewer, and on row 1 when it has 40 or more.
//   Fixtures: ListHeaderFilterNewLineBoundaryObjects.al; PB, the List without OnNewRecord, is in ...ActionObjects.al.
// Each test: OpenEdit on a view without rows, then the steps of its name: header filter 1 (SecondFilter: filter 2 first, a view of
//   3 rows), First and Next, after the action MNone for Action; or OK.
//   Observed after each step: NoCtl/NoteCtl:triggers that ran (R, C = OnAfterGetRecord, OnAfterGetCurrRecord, W1_K003 =
//   OnNewRecord with BelowxRec true and xRec = K003, the last row of the view, A/a = start/end of the action, R1-20 = rows 1 to 20 in turn); db = row
//   count;stored rows No/Batch/Note/Kind. OnNewRecord sets Note = 'new', so "/new" is the new line.
// Measured on BC 28.5, two runs with equal results.
// BC versions: 27-29

codeunit 80129 "NLA Boundary Tests"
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
    procedure e_EM_38_First()
    // CLAIM: page EM, 38 rows in the view of filter 1; OpenEdit on a view without rows, then 1, First, Next.
    var
        P: TestPage "NLA EM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 38);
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
        Observer.Expect('1f1', '/new:V;v;R1-20;R1;R20-38;R1;R1;C1;W1_K038;C_/new;');
        Observer.Expect('2First', 'true,K001/:R1;R1;C1;');
        Observer.Expect('3Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '38');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_39_First()
    // CLAIM: page EM, 39 rows in the view of filter 1; OpenEdit on a view without rows, then 1, First, Next.
    var
        P: TestPage "NLA EM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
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
        Observer.Expect('1f1', '/new:V;v;R1-20;R1;R20-39;R1;R1;C1;W1_K039;C_/new;');
        Observer.Expect('2First', 'true,K001/:R1;R1;C1;');
        Observer.Expect('3Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '39');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_40_First()
    // CLAIM: page EM, 40 rows in the view of filter 1; OpenEdit on a view without rows, then 1, First, Next.
    var
        P: TestPage "NLA EM";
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
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2First', 'true,K001/:');
        Observer.Expect('3Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '40');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_41_First()
    // CLAIM: page EM, 41 rows in the view of filter 1; OpenEdit on a view without rows, then 1, First, Next.
    var
        P: TestPage "NLA EM";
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
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2First', 'true,K001/:');
        Observer.Expect('3Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '41');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_38_SecondFilter()
    // CLAIM: page EM, 38 rows in the view of filter 1, 3 rows in the view of filter 2; OpenEdit on a view without rows, then 2, 1, First, Next.
    var
        P: TestPage "NLA EM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 38);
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
        Observer.Expect('1f2', '/new:V;v;R201-203;R201;R201;C201;W1_K203;C_/new;');
        Observer.Expect('2f1', '/new:V;v;R1-20;R1;R20-38;R1;R1;C1;W1_K038;C_/new;');
        Observer.Expect('3First', 'true,K001/:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '41');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_39_SecondFilter()
    // CLAIM: page EM, 39 rows in the view of filter 1, 3 rows in the view of filter 2; OpenEdit on a view without rows, then 2, 1, First, Next.
    var
        P: TestPage "NLA EM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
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
        Observer.Expect('1f2', '/new:V;v;R201-203;R201;R201;C201;W1_K203;C_/new;');
        Observer.Expect('2f1', '/new:V;v;R1-20;R1;R20-39;R1;R1;C1;W1_K039;C_/new;');
        Observer.Expect('3First', 'true,K001/:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '42');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_40_SecondFilter()
    // CLAIM: page EM, 40 rows in the view of filter 1, 3 rows in the view of filter 2; OpenEdit on a view without rows, then 2, 1, First, Next.
    var
        P: TestPage "NLA EM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 40);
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
        Observer.Expect('1f2', '/new:V;v;R201-203;R201;R201;C201;W1_K203;C_/new;');
        Observer.Expect('2f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001/:');
        Observer.Expect('4Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '43');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_41_SecondFilter()
    // CLAIM: page EM, 41 rows in the view of filter 1, 3 rows in the view of filter 2; OpenEdit on a view without rows, then 2, 1, First, Next.
    var
        P: TestPage "NLA EM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 41);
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
        Observer.Expect('1f2', '/new:V;v;R201-203;R201;R201;C201;W1_K203;C_/new;');
        Observer.Expect('2f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001/:');
        Observer.Expect('4Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '44');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_38_Action()
    // CLAIM: page EM, 38 rows in the view of filter 1; OpenEdit on a view without rows, then 1, action MNone, First, Next.
    var
        P: TestPage "NLA EM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 38);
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
        Observer.Expect('1f1', '/new:V;v;R1-20;R1;R20-38;R1;R1;C1;W1_K038;C_/new;');
        Observer.Expect('2MNone', '/new:R_/new;A_/new;a_/new;R1;R1-20;R1;R20-38;R1;R1;C1;W1_K038;C_/new;');
        Observer.Expect('3First', 'true,K001/:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '38');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_39_Action()
    // CLAIM: page EM, 39 rows in the view of filter 1; OpenEdit on a view without rows, then 1, action MNone, First, Next.
    var
        P: TestPage "NLA EM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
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
        Observer.Expect('1f1', '/new:V;v;R1-20;R1;R20-39;R1;R1;C1;W1_K039;C_/new;');
        Observer.Expect('2MNone', '/new:R_/new;A_/new;a_/new;R1;R1-20;R1;R20-39;R1;R1;C1;W1_K039;C_/new;');
        Observer.Expect('3First', 'true,K001/:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '39');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_40_Action()
    // CLAIM: page EM, 40 rows in the view of filter 1; OpenEdit on a view without rows, then 1, action MNone, First, Next.
    var
        P: TestPage "NLA EM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 40);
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
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2MNone', 'K001/:R1;A1;a1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001/:');
        Observer.Expect('4Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '40');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_41_Action()
    // CLAIM: page EM, 41 rows in the view of filter 1; OpenEdit on a view without rows, then 1, action MNone, First, Next.
    var
        P: TestPage "NLA EM";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 41);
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
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2MNone', 'K001/:R1;A1;a1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3First', 'true,K001/:');
        Observer.Expect('4Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '41');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_38_OK()
    // CLAIM: page EM, 38 rows in the view of filter 1; OpenEdit on a view without rows, then 1, OK.
    var
        P: TestPage "NLA EM";
    begin
        Initialize();
        Log.Rows(1, 1, 38);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('2OK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-20;R1;R20-38;R1;R1;C1;W1_K038;C_/new;');
        Observer.Expect('2OK', '');
        Observer.Expect('db', '38');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_39_OK()
    // CLAIM: page EM, 39 rows in the view of filter 1; OpenEdit on a view without rows, then 1, OK.
    var
        P: TestPage "NLA EM";
    begin
        Initialize();
        Log.Rows(1, 1, 39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('2OK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new:V;v;R1-20;R1;R20-39;R1;R1;C1;W1_K039;C_/new;');
        Observer.Expect('2OK', '');
        Observer.Expect('db', '39');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_40_OK()
    // CLAIM: page EM, 40 rows in the view of filter 1; OpenEdit on a view without rows, then 1, OK.
    var
        P: TestPage "NLA EM";
    begin
        Initialize();
        Log.Rows(1, 1, 40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('2OK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2OK', '');
        Observer.Expect('db', '40');
        Observer.Verify();
    end;

    [Test]
    procedure e_EM_41_OK()
    // CLAIM: page EM, 41 rows in the view of filter 1; OpenEdit on a view without rows, then 1, OK.
    var
        P: TestPage "NLA EM";
    begin
        Initialize();
        Log.Rows(1, 1, 41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('2OK', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2OK', '');
        Observer.Expect('db', '41');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_39_First()
    // CLAIM: page PB, 39 rows in the view of filter 1; OpenEdit on a view without rows, then 1, First, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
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
        Observer.Expect('1f1', '/:V;v;R1-20;R1;R20-39;R1;R1;C1;C_;');
        Observer.Expect('2First', 'true,K001/:R1;R1;C1;');
        Observer.Expect('3Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '39');
        Observer.Verify();
    end;

    [Test]
    procedure a_PB_40_First()
    // CLAIM: page PB, 40 rows in the view of filter 1; OpenEdit on a view without rows, then 1, First, Next.
    var
        P: TestPage "NLA PB";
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
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', 'K001/:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2First', 'true,K001/:');
        Observer.Expect('3Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '40');
        Observer.Verify();
    end;
}
