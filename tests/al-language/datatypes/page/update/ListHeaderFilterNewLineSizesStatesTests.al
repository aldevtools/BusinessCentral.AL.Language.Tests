// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ListHeaderFilterNewLineSizesObjects.al
// What is pinned: pages ViewF (where() view), Marked (MarkedOnly) and NewNote (OnNewRecord sets a field): a header filter leaves the cursor on the blank new line of a List. What the
//   next steps (First, Next, Last, Previous, the filter again, another filter, actions) show and which triggers run, for
//   views of different sizes.
// Every test opens with OpenEdit on a view without rows. A number as a step = the header control is set to that batch.
//   Clear = the filter is removed. The test name is Page_Cell; the claim line gives the rows and the steps.
// Log: O = OnOpenPage, V / v = start / end of the OnValidate of the header control, W = OnNewRecord,
//   R<n> = OnAfterGetRecord and C<n> = OnAfterGetCurrRecord of row n, A / a = start / end of an action.
// Measured: BC 28.5 (27.5 and 29.0: by the CI run of the corpus pull request). Every expected value is what BC gave.

codeunit 80152 "HFR States"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "HFR Log";

    local procedure Initialize()
    var
        HfrRow: Record "HFR Row";
    begin
        HfrRow.DeleteAll();
        Log.Start();
    end;

    [Test]
    procedure ViewF_F1()
    // CLAIM: page ViewF, batch 1: rows 1 to 1; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,:W;C_;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewF_N1()
    // CLAIM: page ViewF, batch 1: rows 1 to 1; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,:W;C_;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewF_Nx1()
    // CLAIM: page ViewF, batch 1: rows 1 to 1; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('2 Next', 'false,:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewF_F3()
    // CLAIM: page ViewF, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewF_N3()
    // CLAIM: page ViewF, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1;R3;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewF_Nx3()
    // CLAIM: page ViewF, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3;R1;R1;C1;W;C_;');
        Observer.Expect('2 Next', 'false,:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewF_F5()
    // CLAIM: page ViewF, batch 1: rows 1 to 5; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 5);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-5;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewF_N5()
    // CLAIM: page ViewF, batch 1: rows 1 to 5; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 5);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-5;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1;R3-5;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewF_Nx5()
    // CLAIM: page ViewF, batch 1: rows 1 to 5; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 5);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-5;R1;R1;C1;W;C_;');
        Observer.Expect('2 Next', 'false,:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewF_F20()
    // CLAIM: page ViewF, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-20;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewF_N20()
    // CLAIM: page ViewF, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-20;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1;R3-20;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewF_Nx20()
    // CLAIM: page ViewF, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-20;R1;R1;C1;W;C_;');
        Observer.Expect('2 Next', 'false,:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewF_F21()
    // CLAIM: page ViewF, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-21;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewF_N21()
    // CLAIM: page ViewF, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-21;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1;R3-21;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ViewF_Nx21()
    // CLAIM: page ViewF, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR ViewF";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-21;R1;R1;C1;W;C_;');
        Observer.Expect('2 Next', 'false,:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_F1()
    // CLAIM: page Marked, batch 1: rows 1 to 1; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,:W;C_;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_N1()
    // CLAIM: page Marked, batch 1: rows 1 to 1; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,:W;C_;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_Nx1()
    // CLAIM: page Marked, batch 1: rows 1 to 1; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('2 Next', 'false,:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_F3()
    // CLAIM: page Marked, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_N3()
    // CLAIM: page Marked, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1;R3;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_Nx3()
    // CLAIM: page Marked, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3;R1;R1;C1;W;C_;');
        Observer.Expect('2 Next', 'false,:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_F5()
    // CLAIM: page Marked, batch 1: rows 1 to 5; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 5);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-5;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_N5()
    // CLAIM: page Marked, batch 1: rows 1 to 5; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 5);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-5;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1;R3-5;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_Nx5()
    // CLAIM: page Marked, batch 1: rows 1 to 5; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 5);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-5;R1;R1;C1;W;C_;');
        Observer.Expect('2 Next', 'false,:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_F20()
    // CLAIM: page Marked, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-20;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_N20()
    // CLAIM: page Marked, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-20;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1;R3-20;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_Nx20()
    // CLAIM: page Marked, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-20;R1;R1;C1;W;C_;');
        Observer.Expect('2 Next', 'false,:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_F21()
    // CLAIM: page Marked, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-21;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_N21()
    // CLAIM: page Marked, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-21;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1;R3-21;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Marked_Nx21()
    // CLAIM: page Marked, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR Marked";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R3-21;R1;R1;C1;W;C_;');
        Observer.Expect('2 Next', 'false,:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_F1()
    // CLAIM: page NewNote, batch 1: rows 1 to 1; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1;R1;C1;W;C_new;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,new:W;C_new;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_N1()
    // CLAIM: page NewNote, batch 1: rows 1 to 1; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1;R1;C1;W;C_new;');
        Observer.Expect('2 Nothing', 'new:R_new;A_new;a_new;R1;R1;R1;C1;W;C_new;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,new:W;C_new;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_Nx1()
    // CLAIM: page NewNote, batch 1: rows 1 to 1; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1;R1;C1;W;C_new;');
        Observer.Expect('2 Next', 'false,new:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_F3()
    // CLAIM: page NewNote, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1-3;R1;R1;C1;W;C_new;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_N3()
    // CLAIM: page NewNote, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1-3;R1;R1;C1;W;C_new;');
        Observer.Expect('2 Nothing', 'new:R_new;A_new;a_new;R1;R1-3;R1;R1;C1;W;C_new;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_Nx3()
    // CLAIM: page NewNote, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1-3;R1;R1;C1;W;C_new;');
        Observer.Expect('2 Next', 'false,new:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_F5()
    // CLAIM: page NewNote, batch 1: rows 1 to 5; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 5);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1-5;R1;R1;C1;W;C_new;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_N5()
    // CLAIM: page NewNote, batch 1: rows 1 to 5; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 5);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1-5;R1;R1;C1;W;C_new;');
        Observer.Expect('2 Nothing', 'new:R_new;A_new;a_new;R1;R1-5;R1;R1;C1;W;C_new;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_Nx5()
    // CLAIM: page NewNote, batch 1: rows 1 to 5; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 5);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1-5;R1;R1;C1;W;C_new;');
        Observer.Expect('2 Next', 'false,new:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_F20()
    // CLAIM: page NewNote, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1-20;R1;R1;C1;W;C_new;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_N20()
    // CLAIM: page NewNote, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1-20;R1;R1;C1;W;C_new;');
        Observer.Expect('2 Nothing', 'new:R_new;A_new;a_new;R1;R1-20;R1;R1;C1;W;C_new;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_Nx20()
    // CLAIM: page NewNote, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1-20;R1;R1;C1;W;C_new;');
        Observer.Expect('2 Next', 'false,new:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_F21()
    // CLAIM: page NewNote, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('2 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1-20;R1;R20-21;R1;R1;C1;W;C_new;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_N21()
    // CLAIM: page NewNote, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('2 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1-20;R1;R20-21;R1;R1;C1;W;C_new;');
        Observer.Expect('2 Nothing', 'new:R_new;A_new;a_new;R1;R1-20;R1;R20-21;R1;R1;C1;W;C_new;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure NewNote_Nx21()
    // CLAIM: page NewNote, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, Next, Close.
    var
        P: TestPage "HFR NewNote";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('2 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', 'new:O;W;C_new;W;C_new;');
        Observer.Expect('1 1', 'new:V;v;R1-20;R1;R20-21;R1;R1;C1;W;C_new;');
        Observer.Expect('2 Next', 'false,new:');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;
}
