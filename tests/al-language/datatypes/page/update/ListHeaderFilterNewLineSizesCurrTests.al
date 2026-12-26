// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ListHeaderFilterNewLineSizesObjects.al
// What is pinned: page Curr (OnAfterGetCurrRecord only): a header filter leaves the cursor on the blank new line of a List. What the
//   next steps (First, Next, Last, Previous, the filter again, another filter, actions) show and which triggers run, for
//   views of different sizes.
// Every test opens with OpenEdit on a view without rows. A number as a step = the header control is set to that batch.
//   Clear = the filter is removed. The test name is Page_Cell; the claim line gives the rows and the steps.
// Log: O = OnOpenPage, V / v = start / end of the OnValidate of the header control, W = OnNewRecord,
//   R<n> = OnAfterGetRecord and C<n> = OnAfterGetCurrRecord of row n, A / a = start / end of an action.
// Measured: BC 28.5 (27.5 and 29.0: by the CI run of the corpus pull request). Every expected value is what BC gave.

codeunit 80147 "HFR Curr"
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
    procedure Curr_F1()
    // CLAIM: page Curr, batch 1: rows 1 to 1; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 First', 'true,K001:C1;');
        Observer.Expect('3 Next', 'true,:C_;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_F2()
    // CLAIM: page Curr, batch 1: rows 1 to 2; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 2);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 First', 'true,K001:C1;');
        Observer.Expect('3 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_F19()
    // CLAIM: page Curr, batch 1: rows 1 to 19; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 19);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 First', 'true,K001:C1;');
        Observer.Expect('3 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_F21()
    // CLAIM: page Curr, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 First', 'true,K001:C1;');
        Observer.Expect('3 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_F22()
    // CLAIM: page Curr, batch 1: rows 1 to 22; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 22);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 First', 'true,K001:C1;');
        Observer.Expect('3 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_F38()
    // CLAIM: page Curr, batch 1: rows 1 to 38; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 38);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 First', 'true,K001:C1;');
        Observer.Expect('3 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_F39()
    // CLAIM: page Curr, batch 1: rows 1 to 39; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 First', 'true,K001:C1;');
        Observer.Expect('3 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_F40()
    // CLAIM: page Curr, batch 1: rows 1 to 40; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 40);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', 'K001:V;v;C1;');
        Observer.Expect('2 First', 'true,K001:');
        Observer.Expect('3 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_F41()
    // CLAIM: page Curr, batch 1: rows 1 to 41; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 41);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', 'K001:V;v;C1;');
        Observer.Expect('2 First', 'true,K001:');
        Observer.Expect('3 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_F42()
    // CLAIM: page Curr, batch 1: rows 1 to 42; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 42);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', 'K001:V;v;C1;');
        Observer.Expect('2 First', 'true,K001:');
        Observer.Expect('3 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_F60()
    // CLAIM: page Curr, batch 1: rows 1 to 60; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 60);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', 'K001:V;v;C1;');
        Observer.Expect('2 First', 'true,K001:');
        Observer.Expect('3 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_F61()
    // CLAIM: page Curr, batch 1: rows 1 to 61; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 61);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', 'K001:V;v;C1;');
        Observer.Expect('2 First', 'true,K001:');
        Observer.Expect('3 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L1()
    // CLAIM: page Curr, batch 1: rows 1 to 1; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,:C_;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L2()
    // CLAIM: page Curr, batch 1: rows 1 to 2; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 2);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L10()
    // CLAIM: page Curr, batch 1: rows 1 to 10; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 10);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L19()
    // CLAIM: page Curr, batch 1: rows 1 to 19; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 19);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L20()
    // CLAIM: page Curr, batch 1: rows 1 to 20; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L21()
    // CLAIM: page Curr, batch 1: rows 1 to 21; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L22()
    // CLAIM: page Curr, batch 1: rows 1 to 22; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 22);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L38()
    // CLAIM: page Curr, batch 1: rows 1 to 38; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 38);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L39()
    // CLAIM: page Curr, batch 1: rows 1 to 39; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L40()
    // CLAIM: page Curr, batch 1: rows 1 to 40; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 40);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', 'K001:V;v;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L41()
    // CLAIM: page Curr, batch 1: rows 1 to 41; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 41);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', 'K001:V;v;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L42()
    // CLAIM: page Curr, batch 1: rows 1 to 42; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 42);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', 'K001:V;v;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L45()
    // CLAIM: page Curr, batch 1: rows 1 to 45; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', 'K001:V;v;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L60()
    // CLAIM: page Curr, batch 1: rows 1 to 60; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 60);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', 'K001:V;v;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_L61()
    // CLAIM: page Curr, batch 1: rows 1 to 61; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 61);
        Log.Rows(2, 201, 203);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(2);
        Observer.Observe('1 2', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 2', ':V;v;C201;C_;');
        Observer.Expect('2 1', 'K001:V;v;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_A19()
    // CLAIM: page Curr, batch 1: rows 1 to 19; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 19);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 1', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_A20()
    // CLAIM: page Curr, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 1', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_A21()
    // CLAIM: page Curr, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 1', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_A22()
    // CLAIM: page Curr, batch 1: rows 1 to 22; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 22);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 1', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_A39()
    // CLAIM: page Curr, batch 1: rows 1 to 39; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 1', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_A40()
    // CLAIM: page Curr, batch 1: rows 1 to 40; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', 'K001:V;v;C1;');
        Observer.Expect('2 1', 'K001:V;v;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_A41()
    // CLAIM: page Curr, batch 1: rows 1 to 41; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', 'K001:V;v;C1;');
        Observer.Expect('2 1', 'K001:V;v;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_A45()
    // CLAIM: page Curr, batch 1: rows 1 to 45; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('2 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', 'K001:V;v;C1;');
        Observer.Expect('2 1', 'K001:V;v;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_N19()
    // CLAIM: page Curr, batch 1: rows 1 to 19; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 19);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Nothing', ':A_;a_;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_N20()
    // CLAIM: page Curr, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Curr";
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Nothing', ':A_;a_;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_N21()
    // CLAIM: page Curr, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Curr";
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Nothing', ':A_;a_;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_N22()
    // CLAIM: page Curr, batch 1: rows 1 to 22; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 22);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Nothing', ':A_;a_;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_N39()
    // CLAIM: page Curr, batch 1: rows 1 to 39; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Nothing', ':A_;a_;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_N40()
    // CLAIM: page Curr, batch 1: rows 1 to 40; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 40);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', 'K001:V;v;C1;');
        Observer.Expect('2 Nothing', 'K001:A1;a1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_N41()
    // CLAIM: page Curr, batch 1: rows 1 to 41; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 41);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', 'K001:V;v;C1;');
        Observer.Expect('2 Nothing', 'K001:A1;a1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_N45()
    // CLAIM: page Curr, batch 1: rows 1 to 45; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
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
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', 'K001:V;v;C1;');
        Observer.Expect('2 Nothing', 'K001:A1;a1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_E19()
    // CLAIM: page Curr, batch 1: rows 1 to 19; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 19);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2 Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('3 Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Last', 'true,K019:C_;C_;C19;');
        Observer.Expect('3 Previous', 'true,K018:C18;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_E20()
    // CLAIM: page Curr, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2 Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('3 Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Last', 'true,K020:C_;C_;C20;');
        Observer.Expect('3 Previous', 'true,K019:C19;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_E21()
    // CLAIM: page Curr, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2 Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('3 Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Last', 'true,K021:C_;C_;C21;');
        Observer.Expect('3 Previous', 'true,K020:C20;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_E22()
    // CLAIM: page Curr, batch 1: rows 1 to 22; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 22);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2 Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('3 Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Last', 'true,K022:C_;C_;C22;');
        Observer.Expect('3 Previous', 'true,K021:C21;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_E39()
    // CLAIM: page Curr, batch 1: rows 1 to 39; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 39);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2 Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('3 Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Last', 'true,K039:C_;C_;C39;');
        Observer.Expect('3 Previous', 'true,K038:C38;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_E40()
    // CLAIM: page Curr, batch 1: rows 1 to 40; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2 Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('3 Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', 'K001:V;v;C1;');
        Observer.Expect('2 Last', 'true,K040:C_;C40;');
        Observer.Expect('3 Previous', 'true,K039:C39;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_E41()
    // CLAIM: page Curr, batch 1: rows 1 to 41; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2 Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('3 Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', 'K001:V;v;C1;');
        Observer.Expect('2 Last', 'true,K041:C_;C41;');
        Observer.Expect('3 Previous', 'true,K040:C40;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_E45()
    // CLAIM: page Curr, batch 1: rows 1 to 45; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Last();
        Observer.Observe('2 Last', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Previous();
        Observer.Observe('3 Previous', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', 'K001:V;v;C1;');
        Observer.Expect('2 Last', 'true,K045:C_;C45;');
        Observer.Expect('3 Previous', 'true,K044:C44;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M10B1()
    // CLAIM: page Curr, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 10; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 1);
        Log.Rows(1, 2, 2);
        Log.Rows(3, 3, 10);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C2;C_;');
        Observer.Expect('2 Clear', ':V;v;C2;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M10Mid()
    // CLAIM: page Curr, batch 3: rows 1 to 4; batch 1: rows 5 to 5; batch 3: rows 6 to 10; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 4);
        Log.Rows(1, 5, 5);
        Log.Rows(3, 6, 10);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C5;C_;');
        Observer.Expect('2 Clear', ':V;v;C5;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M10End()
    // CLAIM: page Curr, batch 3: rows 1 to 9; batch 1: rows 10 to 10; batch 3: rows 11 to 10; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 9);
        Log.Rows(1, 10, 10);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C10;C_;');
        Observer.Expect('2 Clear', ':V;v;C10;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M10Top()
    // CLAIM: page Curr, batch 1: rows 1 to 1; batch 3: rows 2 to 10; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Rows(3, 2, 10);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Clear', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M20B1()
    // CLAIM: page Curr, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 20; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 1);
        Log.Rows(1, 2, 2);
        Log.Rows(3, 3, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C2;C_;');
        Observer.Expect('2 Clear', ':V;v;C2;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M20Mid()
    // CLAIM: page Curr, batch 3: rows 1 to 9; batch 1: rows 10 to 10; batch 3: rows 11 to 20; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 9);
        Log.Rows(1, 10, 10);
        Log.Rows(3, 11, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C10;C_;');
        Observer.Expect('2 Clear', ':V;v;C10;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M20End()
    // CLAIM: page Curr, batch 3: rows 1 to 19; batch 1: rows 20 to 20; batch 3: rows 21 to 20; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 19);
        Log.Rows(1, 20, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C20;C_;');
        Observer.Expect('2 Clear', ':V;v;C20;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M20Top()
    // CLAIM: page Curr, batch 1: rows 1 to 1; batch 3: rows 2 to 20; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Rows(3, 2, 20);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Clear', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M21B1()
    // CLAIM: page Curr, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 21; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 1);
        Log.Rows(1, 2, 2);
        Log.Rows(3, 3, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C2;C_;');
        Observer.Expect('2 Clear', ':V;v;C2;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M21Mid()
    // CLAIM: page Curr, batch 3: rows 1 to 9; batch 1: rows 10 to 10; batch 3: rows 11 to 21; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 9);
        Log.Rows(1, 10, 10);
        Log.Rows(3, 11, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C10;C_;');
        Observer.Expect('2 Clear', ':V;v;C10;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M21End()
    // CLAIM: page Curr, batch 3: rows 1 to 20; batch 1: rows 21 to 21; batch 3: rows 22 to 21; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 20);
        Log.Rows(1, 21, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C21;C_;');
        Observer.Expect('2 Clear', ':V;v;C21;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M21Top()
    // CLAIM: page Curr, batch 1: rows 1 to 1; batch 3: rows 2 to 21; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Rows(3, 2, 21);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Clear', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M22B1()
    // CLAIM: page Curr, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 22; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 1);
        Log.Rows(1, 2, 2);
        Log.Rows(3, 3, 22);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C2;C_;');
        Observer.Expect('2 Clear', ':V;v;C2;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M22Mid()
    // CLAIM: page Curr, batch 3: rows 1 to 10; batch 1: rows 11 to 11; batch 3: rows 12 to 22; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 10);
        Log.Rows(1, 11, 11);
        Log.Rows(3, 12, 22);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C11;C_;');
        Observer.Expect('2 Clear', ':V;v;C11;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M22End()
    // CLAIM: page Curr, batch 3: rows 1 to 21; batch 1: rows 22 to 22; batch 3: rows 23 to 22; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 21);
        Log.Rows(1, 22, 22);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C22;C_;');
        Observer.Expect('2 Clear', ':V;v;C22;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M22Top()
    // CLAIM: page Curr, batch 1: rows 1 to 1; batch 3: rows 2 to 22; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Rows(3, 2, 22);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Clear', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M25B1()
    // CLAIM: page Curr, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 25; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 1);
        Log.Rows(1, 2, 2);
        Log.Rows(3, 3, 25);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C2;C_;');
        Observer.Expect('2 Clear', ':V;v;C2;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M25Mid()
    // CLAIM: page Curr, batch 3: rows 1 to 11; batch 1: rows 12 to 12; batch 3: rows 13 to 25; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 11);
        Log.Rows(1, 12, 12);
        Log.Rows(3, 13, 25);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C12;C_;');
        Observer.Expect('2 Clear', ':V;v;C12;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M25End()
    // CLAIM: page Curr, batch 3: rows 1 to 24; batch 1: rows 25 to 25; batch 3: rows 26 to 25; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 24);
        Log.Rows(1, 25, 25);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C25;C_;');
        Observer.Expect('2 Clear', ':V;v;C25;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M25Top()
    // CLAIM: page Curr, batch 1: rows 1 to 1; batch 3: rows 2 to 25; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Rows(3, 2, 25);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Clear', ':V;v;C1;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M40B1()
    // CLAIM: page Curr, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 40; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 1);
        Log.Rows(1, 2, 2);
        Log.Rows(3, 3, 40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C2;C_;');
        Observer.Expect('2 Clear', ':V;v;C2;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M40Mid()
    // CLAIM: page Curr, batch 3: rows 1 to 19; batch 1: rows 20 to 20; batch 3: rows 21 to 40; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 19);
        Log.Rows(1, 20, 20);
        Log.Rows(3, 21, 40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C20;C_;');
        Observer.Expect('2 Clear', ':V;v;C20;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M40End()
    // CLAIM: page Curr, batch 3: rows 1 to 39; batch 1: rows 40 to 40; batch 3: rows 41 to 40; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 39);
        Log.Rows(1, 40, 40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C40;C_;');
        Observer.Expect('2 Clear', ':V;v;C40;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M40Top()
    // CLAIM: page Curr, batch 1: rows 1 to 1; batch 3: rows 2 to 40; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Rows(3, 2, 40);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Clear', 'K001:V;v;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M41B1()
    // CLAIM: page Curr, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 41; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 1);
        Log.Rows(1, 2, 2);
        Log.Rows(3, 3, 41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C2;C_;');
        Observer.Expect('2 Clear', 'K002:V;v;C2;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M41Mid()
    // CLAIM: page Curr, batch 3: rows 1 to 19; batch 1: rows 20 to 20; batch 3: rows 21 to 41; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 19);
        Log.Rows(1, 20, 20);
        Log.Rows(3, 21, 41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C20;C_;');
        Observer.Expect('2 Clear', ':V;v;C20;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M41End()
    // CLAIM: page Curr, batch 3: rows 1 to 40; batch 1: rows 41 to 41; batch 3: rows 42 to 41; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 40);
        Log.Rows(1, 41, 41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C41;C_;');
        Observer.Expect('2 Clear', ':V;v;C41;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M41Top()
    // CLAIM: page Curr, batch 1: rows 1 to 1; batch 3: rows 2 to 41; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Rows(3, 2, 41);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Clear', 'K001:V;v;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M45B1()
    // CLAIM: page Curr, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 45; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 1);
        Log.Rows(1, 2, 2);
        Log.Rows(3, 3, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C2;C_;');
        Observer.Expect('2 Clear', 'K002:V;v;C2;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M45Mid()
    // CLAIM: page Curr, batch 3: rows 1 to 21; batch 1: rows 22 to 22; batch 3: rows 23 to 45; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 21);
        Log.Rows(1, 22, 22);
        Log.Rows(3, 23, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C22;C_;');
        Observer.Expect('2 Clear', ':V;v;C22;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M45End()
    // CLAIM: page Curr, batch 3: rows 1 to 44; batch 1: rows 45 to 45; batch 3: rows 46 to 45; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(3, 1, 44);
        Log.Rows(1, 45, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C45;C_;');
        Observer.Expect('2 Clear', ':V;v;C45;C_;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_M45Top()
    // CLAIM: page Curr, batch 1: rows 1 to 1; batch 3: rows 2 to 45; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        Log.Rows(3, 2, 45);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.ClearCtl.SetValue(1);
        Observer.Observe('2 Clear', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 Clear', 'K001:V;v;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_FindFirst()
    // CLAIM: page Curr, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindFirst, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.FindFirst.Invoke();
        Observer.Observe('2 FindFirst', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 FindFirst', 'K001:A_;a1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_FindFirst_Read()
    // CLAIM: page Curr, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindFirst, Nothing, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.FindFirst.Invoke();
        Observer.Observe('2 FindFirst', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 FindFirst', 'K001:A_;a1;C1;');
        Observer.Expect('3 Nothing', 'K001:A1;a1;C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_FindFirstUpd()
    // CLAIM: page Curr, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindFirstUpd, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.FindFirstUpd.Invoke();
        Observer.Observe('2 FindFirstUpd', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 FindFirstUpd', 'K001:A_;a1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_FindFirstUpd_Read()
    // CLAIM: page Curr, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindFirstUpd, Nothing, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.FindFirstUpd.Invoke();
        Observer.Observe('2 FindFirstUpd', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 FindFirstUpd', 'K001:A_;a1;C1;');
        Observer.Expect('3 Nothing', 'K001:A1;a1;C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_GetMid()
    // CLAIM: page Curr, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, GetMid, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.GetMid.Invoke();
        Observer.Observe('2 GetMid', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 GetMid', 'K002:A_;a2;C2;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_GetMid_Read()
    // CLAIM: page Curr, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, GetMid, Nothing, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.GetMid.Invoke();
        Observer.Observe('2 GetMid', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 GetMid', 'K002:A_;a2;C2;');
        Observer.Expect('3 Nothing', 'K002:A2;a2;C2;');
        Observer.Expect('4 Next', 'true,K003:C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_GetMidUpd()
    // CLAIM: page Curr, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, GetMidUpd, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.GetMidUpd.Invoke();
        Observer.Observe('2 GetMidUpd', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 GetMidUpd', 'K002:A_;a2;C2;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_GetMidUpd_Read()
    // CLAIM: page Curr, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, GetMidUpd, Nothing, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.GetMidUpd.Invoke();
        Observer.Observe('2 GetMidUpd', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 GetMidUpd', 'K002:A_;a2;C2;');
        Observer.Expect('3 Nothing', 'K002:A2;a2;C2;');
        Observer.Expect('4 Next', 'true,K003:C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_FindNext()
    // CLAIM: page Curr, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindNext, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.FindNext.Invoke();
        Observer.Observe('2 FindNext', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 FindNext', 'K002:A_;a2;C2;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_FindNext_Read()
    // CLAIM: page Curr, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindNext, Nothing, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.FindNext.Invoke();
        Observer.Observe('2 FindNext', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 FindNext', 'K002:A_;a2;C2;');
        Observer.Expect('3 Nothing', 'K002:A2;a2;C2;');
        Observer.Expect('4 Next', 'true,K003:C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_FindNextUpd()
    // CLAIM: page Curr, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindNextUpd, First, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.FindNextUpd.Invoke();
        Observer.Observe('2 FindNextUpd', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3 First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 FindNextUpd', 'K002:A_;a2;C2;');
        Observer.Expect('3 First', 'true,K001:C1;');
        Observer.Expect('4 Next', 'true,K002:C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Curr_FindNextUpd_Read()
    // CLAIM: page Curr, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindNextUpd, Nothing, Next, Close.
    var
        P: TestPage "HFR Curr";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1 1', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.FindNextUpd.Invoke();
        Observer.Observe('2 FindNextUpd', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Nothing.Invoke();
        Observer.Observe('3 Nothing', P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4 Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('Close', Log.Take());
        Observer.Expect('open', ':O;C_;C_;');
        Observer.Expect('1 1', ':V;v;C1;C_;');
        Observer.Expect('2 FindNextUpd', 'K002:A_;a2;C2;');
        Observer.Expect('3 Nothing', 'K002:A2;a2;C2;');
        Observer.Expect('4 Next', 'true,K003:C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;
}
