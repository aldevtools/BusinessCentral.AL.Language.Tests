// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ListHeaderFilterNewLineSizesObjects.al
// What is pinned: page Both (OnNewRecord, OnAfterGetRecord and OnAfterGetCurrRecord): a header filter leaves the cursor on the blank new line of a List. What the
//   next steps (First, Next, Last, Previous, the filter again, another filter, actions) show and which triggers run, for
//   views of different sizes.
// Every test opens with OpenEdit on a view without rows. A number as a step = the header control is set to that batch.
//   Clear = the filter is removed. The test name is Page_Cell; the claim line gives the rows and the steps.
// Log: O = OnOpenPage, V / v = start / end of the OnValidate of the header control, W = OnNewRecord,
//   R<n> = OnAfterGetRecord and C<n> = OnAfterGetCurrRecord of row n, A / a = start / end of an action.
// Measured: BC 28.5 (27.5 and 29.0: by the CI run of the corpus pull request). Every expected value is what BC gave.

codeunit 80146 "HFR Both"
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
    procedure Both_F1()
    // CLAIM: page Both, batch 1: rows 1 to 1; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
    procedure Both_F2()
    // CLAIM: page Both, batch 1: rows 1 to 2; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-2;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_F10()
    // CLAIM: page Both, batch 1: rows 1 to 10; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 10);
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
        Observer.Expect('1 1', ':V;v;R1-10;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_F19()
    // CLAIM: page Both, batch 1: rows 1 to 19; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-19;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_F20()
    // CLAIM: page Both, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('1 1', ':V;v;R1-20;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_F21()
    // CLAIM: page Both, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('1 1', ':V;v;R1-20;R1;R20-21;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_F22()
    // CLAIM: page Both, batch 1: rows 1 to 22; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-20;R1;R20-22;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_F38()
    // CLAIM: page Both, batch 1: rows 1 to 38; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-20;R1;R20-38;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_F39()
    // CLAIM: page Both, batch 1: rows 1 to 39; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_F40()
    // CLAIM: page Both, batch 1: rows 1 to 40; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 First', 'true,K001:');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_F41()
    // CLAIM: page Both, batch 1: rows 1 to 41; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 First', 'true,K001:');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_F42()
    // CLAIM: page Both, batch 1: rows 1 to 42; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 First', 'true,K001:');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_F45()
    // CLAIM: page Both, batch 1: rows 1 to 45; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 45);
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
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 First', 'true,K001:');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_F60()
    // CLAIM: page Both, batch 1: rows 1 to 60; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 First', 'true,K001:');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_F61()
    // CLAIM: page Both, batch 1: rows 1 to 61; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 First', 'true,K001:');
        Observer.Expect('3 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L1()
    // CLAIM: page Both, batch 1: rows 1 to 1; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,:W;C_;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L2()
    // CLAIM: page Both, batch 1: rows 1 to 2; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', ':V;v;R1-2;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L10()
    // CLAIM: page Both, batch 1: rows 1 to 10; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', ':V;v;R1-10;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L19()
    // CLAIM: page Both, batch 1: rows 1 to 19; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', ':V;v;R1-19;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L20()
    // CLAIM: page Both, batch 1: rows 1 to 20; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', ':V;v;R1-20;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L21()
    // CLAIM: page Both, batch 1: rows 1 to 21; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', ':V;v;R1-20;R1;R20-21;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L22()
    // CLAIM: page Both, batch 1: rows 1 to 22; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', ':V;v;R1-20;R1;R20-22;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L38()
    // CLAIM: page Both, batch 1: rows 1 to 38; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', ':V;v;R1-20;R1;R20-38;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L39()
    // CLAIM: page Both, batch 1: rows 1 to 39; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', ':V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L40()
    // CLAIM: page Both, batch 1: rows 1 to 40; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L41()
    // CLAIM: page Both, batch 1: rows 1 to 41; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L42()
    // CLAIM: page Both, batch 1: rows 1 to 42; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L45()
    // CLAIM: page Both, batch 1: rows 1 to 45; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L60()
    // CLAIM: page Both, batch 1: rows 1 to 60; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_L61()
    // CLAIM: page Both, batch 1: rows 1 to 61; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 2', ':V;v;R201-203;R201;R201;C201;W;C_;');
        Observer.Expect('2 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_A19()
    // CLAIM: page Both, batch 1: rows 1 to 19; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-19;R1;R1;C1;W;C_;');
        Observer.Expect('2 1', ':V;v;R1;R1-19;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_A20()
    // CLAIM: page Both, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-20;R1;R1;C1;W;C_;');
        Observer.Expect('2 1', ':V;v;R1;R1-20;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_A21()
    // CLAIM: page Both, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-20;R1;R20-21;R1;R1;C1;W;C_;');
        Observer.Expect('2 1', ':V;v;R1;R1-20;R1;R20-21;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_A22()
    // CLAIM: page Both, batch 1: rows 1 to 22; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-20;R1;R20-22;R1;R1;C1;W;C_;');
        Observer.Expect('2 1', ':V;v;R1;R1-20;R1;R20-22;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_A39()
    // CLAIM: page Both, batch 1: rows 1 to 39; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('2 1', ':V;v;R1;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_A40()
    // CLAIM: page Both, batch 1: rows 1 to 40; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_A41()
    // CLAIM: page Both, batch 1: rows 1 to 41; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_A45()
    // CLAIM: page Both, batch 1: rows 1 to 45; OpenEdit on a view without rows, then 1, 1, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_N19()
    // CLAIM: page Both, batch 1: rows 1 to 19; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-19;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-19;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_N20()
    // CLAIM: page Both, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('1 1', ':V;v;R1-20;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-20;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_N21()
    // CLAIM: page Both, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('1 1', ':V;v;R1-20;R1;R20-21;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-20;R1;R20-21;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_N22()
    // CLAIM: page Both, batch 1: rows 1 to 22; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-20;R1;R20-22;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-20;R1;R20-22;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_N39()
    // CLAIM: page Both, batch 1: rows 1 to 39; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_N40()
    // CLAIM: page Both, batch 1: rows 1 to 40; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 Nothing', 'K001:R1;A1;a1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_N41()
    // CLAIM: page Both, batch 1: rows 1 to 41; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 Nothing', 'K001:R1;A1;a1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_N45()
    // CLAIM: page Both, batch 1: rows 1 to 45; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 Nothing', 'K001:R1;A1;a1;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_E19()
    // CLAIM: page Both, batch 1: rows 1 to 19; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-19;R1;R1;C1;W;C_;');
        Observer.Expect('2 Last', 'true,K019:W;C_;W;C_;R19;R19;C19;');
        Observer.Expect('3 Previous', 'true,K018:R18;R18;C18;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_E20()
    // CLAIM: page Both, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-20;R1;R1;C1;W;C_;');
        Observer.Expect('2 Last', 'true,K020:W;C_;W;C_;R20;R20;C20;');
        Observer.Expect('3 Previous', 'true,K019:R19;R19;C19;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_E21()
    // CLAIM: page Both, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-20;R1;R20-21;R1;R1;C1;W;C_;');
        Observer.Expect('2 Last', 'true,K021:W;C_;W;C_;R21;R21;C21;');
        Observer.Expect('3 Previous', 'true,K020:R20;R20;C20;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_E22()
    // CLAIM: page Both, batch 1: rows 1 to 22; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-20;R1;R20-22;R1;R1;C1;W;C_;');
        Observer.Expect('2 Last', 'true,K022:W;C_;W;C_;R22;R22;C22;');
        Observer.Expect('3 Previous', 'true,K021:R21;R21;C21;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_E39()
    // CLAIM: page Both, batch 1: rows 1 to 39; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-20;R1;R20-39;R1;R1;C1;W;C_;');
        Observer.Expect('2 Last', 'true,K039:W;C_;W;C_;R39;R39;C39;');
        Observer.Expect('3 Previous', 'true,K038:R38;R38;C38;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_E40()
    // CLAIM: page Both, batch 1: rows 1 to 40; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 Last', 'true,K040:R40;W;C_;R40;R40;C40;');
        Observer.Expect('3 Previous', 'true,K039:R39;R39;C39;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_E41()
    // CLAIM: page Both, batch 1: rows 1 to 41; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 Last', 'true,K041:R40-41;W;C_;R41;R41;C41;');
        Observer.Expect('3 Previous', 'true,K040:R40;R40;C40;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_E45()
    // CLAIM: page Both, batch 1: rows 1 to 45; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', 'K001:V;v;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('2 Last', 'true,K045:R40-45;W;C_;R45;R45;C45;');
        Observer.Expect('3 Previous', 'true,K044:R44;R44;C44;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M10B1()
    // CLAIM: page Both, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 10; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R2;R2;C2;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R2;R2-10;R2-1;R2;R2;C2;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M10Mid()
    // CLAIM: page Both, batch 3: rows 1 to 4; batch 1: rows 5 to 5; batch 3: rows 6 to 10; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R5;R5;C5;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R5;R5-10;R5-1;R5;R5;C5;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M10End()
    // CLAIM: page Both, batch 3: rows 1 to 9; batch 1: rows 10 to 10; batch 3: rows 11 to 10; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R10;R10;C10;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R10;R10-1;R10;R10;C10;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M10Top()
    // CLAIM: page Both, batch 1: rows 1 to 1; batch 3: rows 2 to 10; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R1;R1-10;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M20B1()
    // CLAIM: page Both, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 20; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R2;R2;C2;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R2;R2-20;R2-1;R2;R2;C2;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M20Mid()
    // CLAIM: page Both, batch 3: rows 1 to 9; batch 1: rows 10 to 10; batch 3: rows 11 to 20; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R10;R10;C10;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R10;R10-20;R10-1;R10;R10;C10;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M20End()
    // CLAIM: page Both, batch 3: rows 1 to 19; batch 1: rows 20 to 20; batch 3: rows 21 to 20; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R20;R20;C20;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R20;R20-1;R20;R20;C20;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M20Top()
    // CLAIM: page Both, batch 1: rows 1 to 1; batch 3: rows 2 to 20; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R1;R1-20;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M21B1()
    // CLAIM: page Both, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 21; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R2;R2;C2;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R2;R2-21;R2-1;R2;R2;C2;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M21Mid()
    // CLAIM: page Both, batch 3: rows 1 to 9; batch 1: rows 10 to 10; batch 3: rows 11 to 21; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R10;R10;C10;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R10;R10-21;R10-1;R10;R10;C10;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M21End()
    // CLAIM: page Both, batch 3: rows 1 to 20; batch 1: rows 21 to 21; batch 3: rows 22 to 21; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R21;R21;C21;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R21;R21-1;R21;R21;C21;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M21Top()
    // CLAIM: page Both, batch 1: rows 1 to 1; batch 3: rows 2 to 21; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R1;R1-20;R1;R20-21;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M22B1()
    // CLAIM: page Both, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 22; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R2;R2;C2;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R2;R2-21;R2-1;R2;R21-22;R2;R2;C2;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M22Mid()
    // CLAIM: page Both, batch 3: rows 1 to 10; batch 1: rows 11 to 11; batch 3: rows 12 to 22; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R11;R11;C11;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R11;R11-22;R11-1;R11;R11;C11;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M22End()
    // CLAIM: page Both, batch 3: rows 1 to 21; batch 1: rows 22 to 22; batch 3: rows 23 to 22; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R22;R22;C22;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R22;R22-2;R22;R2-1;R22;R22;C22;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M22Top()
    // CLAIM: page Both, batch 1: rows 1 to 1; batch 3: rows 2 to 22; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R1;R1-20;R1;R20-22;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M25B1()
    // CLAIM: page Both, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 25; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R2;R2;C2;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R2;R2-21;R2-1;R2;R21-25;R2;R2;C2;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M25Mid()
    // CLAIM: page Both, batch 3: rows 1 to 11; batch 1: rows 12 to 12; batch 3: rows 13 to 25; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R12;R12;C12;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R12;R12-25;R12-1;R12;R12;C12;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M25End()
    // CLAIM: page Both, batch 3: rows 1 to 24; batch 1: rows 25 to 25; batch 3: rows 26 to 25; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R25;R25;C25;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R25;R25-5;R25;R5-1;R25;R25;C25;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M25Top()
    // CLAIM: page Both, batch 1: rows 1 to 1; batch 3: rows 2 to 25; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R1;R1-20;R1;R20-25;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M40B1()
    // CLAIM: page Both, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 40; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R2;R2;C2;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R2;R2-21;R2-1;R2;R21-40;R2;R2;C2;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M40Mid()
    // CLAIM: page Both, batch 3: rows 1 to 19; batch 1: rows 20 to 20; batch 3: rows 21 to 40; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R20;R20;C20;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R20;R20-39;R20-1;R20;R39-40;R20;R20;C20;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M40End()
    // CLAIM: page Both, batch 3: rows 1 to 39; batch 1: rows 40 to 40; batch 3: rows 41 to 40; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R40;R40;C40;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R40;R40-20;R40;R20-1;R40;R40;C40;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M40Top()
    // CLAIM: page Both, batch 1: rows 1 to 1; batch 3: rows 2 to 40; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('2 Clear', 'K001:V;v;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M41B1()
    // CLAIM: page Both, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 41; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R2;R2;C2;W;C_;');
        Observer.Expect('2 Clear', 'K002:V;v;R2;R2-21;R2-1;R2;R21-41;R2;R2;C2;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M41Mid()
    // CLAIM: page Both, batch 3: rows 1 to 19; batch 1: rows 20 to 20; batch 3: rows 21 to 41; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R20;R20;C20;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R20;R20-39;R20-1;R20;R39-41;R20;R20;C20;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M41End()
    // CLAIM: page Both, batch 3: rows 1 to 40; batch 1: rows 41 to 41; batch 3: rows 42 to 41; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R41;R41;C41;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R41;R41-21;R41;R21-1;R41;R41;C41;W;C_;R1;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M41Top()
    // CLAIM: page Both, batch 1: rows 1 to 1; batch 3: rows 2 to 41; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('2 Clear', 'K001:V;v;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M45B1()
    // CLAIM: page Both, batch 3: rows 1 to 1; batch 1: rows 2 to 2; batch 3: rows 3 to 45; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R2;R2;C2;W;C_;');
        Observer.Expect('2 Clear', 'K002:V;v;R2;R2-21;R2-1;R2;R21-41;R2;R2;C2;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M45Mid()
    // CLAIM: page Both, batch 3: rows 1 to 21; batch 1: rows 22 to 22; batch 3: rows 23 to 45; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R22;R22;C22;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R22;R22-41;R22-2;R22;R2-1;R22;R41-45;R22;R22;C22;W;C_;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M45End()
    // CLAIM: page Both, batch 3: rows 1 to 44; batch 1: rows 45 to 45; batch 3: rows 46 to 45; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R45;R45;C45;W;C_;');
        Observer.Expect('2 Clear', ':V;v;R45;R45-25;R45;R25-5;R45;R45;C45;W;C_;R5-1;');
        Observer.Expect('3 First', 'true,K001:R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_M45Top()
    // CLAIM: page Both, batch 1: rows 1 to 1; batch 3: rows 2 to 45; OpenEdit on a view without rows, then 1, Clear, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1;R1;C1;W;C_;');
        Observer.Expect('2 Clear', 'K001:V;v;R1;R1-20;R1;R20-40;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_FindFirst()
    // CLAIM: page Both, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindFirst, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-3;R1;R1;C1;W;C_;');
        Observer.Expect('2 FindFirst', 'K001:R_;A_;a1;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_FindFirst_Read()
    // CLAIM: page Both, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindFirst, Nothing, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-3;R1;R1;C1;W;C_;');
        Observer.Expect('2 FindFirst', 'K001:R_;A_;a1;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3 Nothing', 'K001:R1;A1;a1;R1;R1-3;R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_FindFirstUpd()
    // CLAIM: page Both, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindFirstUpd, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-3;R1;R1;C1;W;C_;');
        Observer.Expect('2 FindFirstUpd', 'K001:R_;A_;a1;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_FindFirstUpd_Read()
    // CLAIM: page Both, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindFirstUpd, Nothing, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-3;R1;R1;C1;W;C_;');
        Observer.Expect('2 FindFirstUpd', 'K001:R_;A_;a1;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3 Nothing', 'K001:R1;A1;a1;R1;R1-3;R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_GetMid()
    // CLAIM: page Both, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, GetMid, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-3;R1;R1;C1;W;C_;');
        Observer.Expect('2 GetMid', 'K002:R_;A_;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_GetMid_Read()
    // CLAIM: page Both, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, GetMid, Nothing, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-3;R1;R1;C1;W;C_;');
        Observer.Expect('2 GetMid', 'K002:R_;A_;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3 Nothing', 'K002:R2;A2;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('4 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_GetMidUpd()
    // CLAIM: page Both, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, GetMidUpd, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-3;R1;R1;C1;W;C_;');
        Observer.Expect('2 GetMidUpd', 'K002:R_;A_;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_GetMidUpd_Read()
    // CLAIM: page Both, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, GetMidUpd, Nothing, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-3;R1;R1;C1;W;C_;');
        Observer.Expect('2 GetMidUpd', 'K002:R_;A_;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3 Nothing', 'K002:R2;A2;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('4 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_FindNext()
    // CLAIM: page Both, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindNext, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-3;R1;R1;C1;W;C_;');
        Observer.Expect('2 FindNext', 'K002:R_;A_;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_FindNext_Read()
    // CLAIM: page Both, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindNext, Nothing, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-3;R1;R1;C1;W;C_;');
        Observer.Expect('2 FindNext', 'K002:R_;A_;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3 Nothing', 'K002:R2;A2;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('4 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_FindNextUpd()
    // CLAIM: page Both, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindNextUpd, First, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-3;R1;R1;C1;W;C_;');
        Observer.Expect('2 FindNextUpd', 'K002:R_;A_;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3 First', 'true,K001:R1;R1;C1;');
        Observer.Expect('4 Next', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_FindNextUpd_Read()
    // CLAIM: page Both, batch 1: rows 1 to 3; OpenEdit on a view without rows, then 1, FindNextUpd, Nothing, Next, Close.
    var
        P: TestPage "HFR Both";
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
        Observer.Expect('open', ':O;W;C_;W;C_;');
        Observer.Expect('1 1', ':V;v;R1-3;R1;R1;C1;W;C_;');
        Observer.Expect('2 FindNextUpd', 'K002:R_;A_;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3 Nothing', 'K002:R2;A2;a2;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('4 Next', 'true,K003:R3;R3;C3;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;
}
