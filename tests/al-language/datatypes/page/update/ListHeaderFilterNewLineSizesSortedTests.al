// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); ListHeaderFilterNewLineSizesObjects.al
// What is pinned: pages RecNewDesc and BothDesc (descending SourceTableView): a header filter leaves the cursor on the blank new line of a List. What the
//   next steps (First, Next, Last, Previous, the filter again, another filter, actions) show and which triggers run, for
//   views of different sizes.
// Every test opens with OpenEdit on a view without rows. A number as a step = the header control is set to that batch.
//   Clear = the filter is removed. The test name is Page_Cell; the claim line gives the rows and the steps.
// Log: O = OnOpenPage, V / v = start / end of the OnValidate of the header control, W = OnNewRecord,
//   R<n> = OnAfterGetRecord and C<n> = OnAfterGetCurrRecord of row n, A / a = start / end of an action.
// Measured: BC 28.5 (27.5 and 29.0: by the CI run of the corpus pull request). Every expected value is what BC gave.

codeunit 80151 "HFR Sorted"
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
    procedure RecNewDesc_F1()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 1; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1;W;');
        Observer.Expect('2 First', 'true,K001:');
        Observer.Expect('3 Next', 'true,:W;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_F2()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 2; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-2;W;');
        Observer.Expect('2 First', 'true,K002:');
        Observer.Expect('3 Next', 'true,K001:');
        Observer.Expect('Close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_F19()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 19; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-19;W;');
        Observer.Expect('2 First', 'true,K019:');
        Observer.Expect('3 Next', 'true,K018:');
        Observer.Expect('Close', 'R18;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_F20()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-20;W;');
        Observer.Expect('2 First', 'true,K020:');
        Observer.Expect('3 Next', 'true,K019:');
        Observer.Expect('Close', 'R19;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_F21()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;W;');
        Observer.Expect('2 First', 'true,K021:');
        Observer.Expect('3 Next', 'true,K020:');
        Observer.Expect('Close', 'R20;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_F22()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 22; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-22;W;');
        Observer.Expect('2 First', 'true,K022:');
        Observer.Expect('3 Next', 'true,K021:');
        Observer.Expect('Close', 'R21;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_F40()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 40; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-40;W;');
        Observer.Expect('2 First', 'true,K040:');
        Observer.Expect('3 Next', 'true,K039:');
        Observer.Expect('Close', 'R39;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_F41()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 41; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-41;W;');
        Observer.Expect('2 First', 'true,K041:R41;');
        Observer.Expect('3 Next', 'true,K040:');
        Observer.Expect('Close', 'R40;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_F45()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 45; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-41;W;');
        Observer.Expect('2 First', 'true,K045:R41-45;');
        Observer.Expect('3 Next', 'true,K044:');
        Observer.Expect('Close', 'R44;');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_F1()
    // CLAIM: page BothDesc, batch 1: rows 1 to 1; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
    procedure BothDesc_F2()
    // CLAIM: page BothDesc, batch 1: rows 1 to 2; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('2 First', 'true,K002:R2;R2;C2;');
        Observer.Expect('3 Next', 'true,K001:R1;R1;C1;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_F19()
    // CLAIM: page BothDesc, batch 1: rows 1 to 19; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('2 First', 'true,K019:R19;R19;C19;');
        Observer.Expect('3 Next', 'true,K018:R18;R18;C18;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_F20()
    // CLAIM: page BothDesc, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('2 First', 'true,K020:R20;R20;C20;');
        Observer.Expect('3 Next', 'true,K019:R19;R19;C19;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_F21()
    // CLAIM: page BothDesc, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K021:R21;R21;C21;');
        Observer.Expect('3 Next', 'true,K020:R20;R20;C20;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_F22()
    // CLAIM: page BothDesc, batch 1: rows 1 to 22; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-22;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K022:R22;R22;C22;');
        Observer.Expect('3 Next', 'true,K021:R21;R21;C21;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_F40()
    // CLAIM: page BothDesc, batch 1: rows 1 to 40; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-40;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K040:R40;R40;C40;');
        Observer.Expect('3 Next', 'true,K039:R39;R39;C39;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_F41()
    // CLAIM: page BothDesc, batch 1: rows 1 to 41; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-41;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K041:R41;R41;R41;C41;');
        Observer.Expect('3 Next', 'true,K040:R40;R40;C40;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_F45()
    // CLAIM: page BothDesc, batch 1: rows 1 to 45; OpenEdit on a view without rows, then 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-41;R1;R1;C1;W;C_;');
        Observer.Expect('2 First', 'true,K045:R41-45;R45;C45;');
        Observer.Expect('3 Next', 'true,K044:R44;R44;C44;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_L1()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 1; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 2', ':V;v;R201-203;W;');
        Observer.Expect('2 1', ':V;v;R1;W;');
        Observer.Expect('3 First', 'true,K001:');
        Observer.Expect('4 Next', 'true,:W;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_L2()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 2; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 2', ':V;v;R201-203;W;');
        Observer.Expect('2 1', ':V;v;R1-2;W;');
        Observer.Expect('3 First', 'true,K002:');
        Observer.Expect('4 Next', 'true,K001:');
        Observer.Expect('Close', 'R1;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_L19()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 19; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 2', ':V;v;R201-203;W;');
        Observer.Expect('2 1', ':V;v;R1-19;W;');
        Observer.Expect('3 First', 'true,K019:');
        Observer.Expect('4 Next', 'true,K018:');
        Observer.Expect('Close', 'R18;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_L20()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 20; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 2', ':V;v;R201-203;W;');
        Observer.Expect('2 1', ':V;v;R1-20;W;');
        Observer.Expect('3 First', 'true,K020:');
        Observer.Expect('4 Next', 'true,K019:');
        Observer.Expect('Close', 'R19;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_L21()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 21; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 2', ':V;v;R201-203;W;');
        Observer.Expect('2 1', ':V;v;R1-21;W;');
        Observer.Expect('3 First', 'true,K021:');
        Observer.Expect('4 Next', 'true,K020:');
        Observer.Expect('Close', 'R20;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_L22()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 22; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 2', ':V;v;R201-203;W;');
        Observer.Expect('2 1', ':V;v;R1-21;R1;R21-22;W;');
        Observer.Expect('3 First', 'true,K022:');
        Observer.Expect('4 Next', 'true,K021:');
        Observer.Expect('Close', 'R21;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_L40()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 40; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 2', ':V;v;R201-203;W;');
        Observer.Expect('2 1', ':V;v;R1-21;R1;R21-40;W;');
        Observer.Expect('3 First', 'true,K040:');
        Observer.Expect('4 Next', 'true,K039:');
        Observer.Expect('Close', 'R39;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_L41()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 41; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 2', ':V;v;R201-203;W;');
        Observer.Expect('2 1', ':V;v;R1-21;R1;R21-41;W;R41;');
        Observer.Expect('3 First', 'true,K041:');
        Observer.Expect('4 Next', 'true,K040:');
        Observer.Expect('Close', 'R40;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_L45()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 45; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 2', ':V;v;R201-203;W;');
        Observer.Expect('2 1', ':V;v;R1-21;R1;R21-41;W;R41-45;');
        Observer.Expect('3 First', 'true,K045:');
        Observer.Expect('4 Next', 'true,K044:');
        Observer.Expect('Close', 'R44;');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_L1()
    // CLAIM: page BothDesc, batch 1: rows 1 to 1; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
    procedure BothDesc_L2()
    // CLAIM: page BothDesc, batch 1: rows 1 to 2; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('3 First', 'true,K002:R2;R2;C2;');
        Observer.Expect('4 Next', 'true,K001:R1;R1;C1;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_L19()
    // CLAIM: page BothDesc, batch 1: rows 1 to 19; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('3 First', 'true,K019:R19;R19;C19;');
        Observer.Expect('4 Next', 'true,K018:R18;R18;C18;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_L20()
    // CLAIM: page BothDesc, batch 1: rows 1 to 20; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('3 First', 'true,K020:R20;R20;C20;');
        Observer.Expect('4 Next', 'true,K019:R19;R19;C19;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_L21()
    // CLAIM: page BothDesc, batch 1: rows 1 to 21; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('2 1', ':V;v;R1-21;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K021:R21;R21;C21;');
        Observer.Expect('4 Next', 'true,K020:R20;R20;C20;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_L22()
    // CLAIM: page BothDesc, batch 1: rows 1 to 22; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('2 1', ':V;v;R1-21;R1;R21-22;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K022:R22;R22;C22;');
        Observer.Expect('4 Next', 'true,K021:R21;R21;C21;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_L40()
    // CLAIM: page BothDesc, batch 1: rows 1 to 40; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('2 1', ':V;v;R1-21;R1;R21-40;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K040:R40;R40;C40;');
        Observer.Expect('4 Next', 'true,K039:R39;R39;C39;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_L41()
    // CLAIM: page BothDesc, batch 1: rows 1 to 41; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('2 1', ':V;v;R1-21;R1;R21-41;R1;R1;C1;W;C_;R41;');
        Observer.Expect('3 First', 'true,K041:R41;R41;C41;');
        Observer.Expect('4 Next', 'true,K040:R40;R40;C40;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_L45()
    // CLAIM: page BothDesc, batch 1: rows 1 to 45; batch 2: rows 201 to 203; OpenEdit on a view without rows, then 2, 1, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('2 1', ':V;v;R1-21;R1;R21-41;R1;R1;C1;W;C_;R41-45;');
        Observer.Expect('3 First', 'true,K045:R45;C45;');
        Observer.Expect('4 Next', 'true,K044:R44;R44;C44;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_N19()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 19; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-19;W;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-19;W;');
        Observer.Expect('3 First', 'true,K019:');
        Observer.Expect('4 Next', 'true,K018:');
        Observer.Expect('Close', 'R18;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_N20()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-20;W;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-20;W;');
        Observer.Expect('3 First', 'true,K020:');
        Observer.Expect('4 Next', 'true,K019:');
        Observer.Expect('Close', 'R19;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_N21()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;W;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-21;W;');
        Observer.Expect('3 First', 'true,K021:');
        Observer.Expect('4 Next', 'true,K020:');
        Observer.Expect('Close', 'R20;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_N22()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 22; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-22;W;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-21;R1;R21-22;W;');
        Observer.Expect('3 First', 'true,K022:');
        Observer.Expect('4 Next', 'true,K021:');
        Observer.Expect('Close', 'R21;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_N39()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 39; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-39;W;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-21;R1;R21-39;W;');
        Observer.Expect('3 First', 'true,K039:');
        Observer.Expect('4 Next', 'true,K038:');
        Observer.Expect('Close', 'R38;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_N40()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 40; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-40;W;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-21;R1;R21-40;W;');
        Observer.Expect('3 First', 'true,K040:');
        Observer.Expect('4 Next', 'true,K039:');
        Observer.Expect('Close', 'R39;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_N41()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 41; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-41;W;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-21;R1;R21-41;R1;R41;W;');
        Observer.Expect('3 First', 'true,K041:');
        Observer.Expect('4 Next', 'true,K040:');
        Observer.Expect('Close', 'R40;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_N45()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 45; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-41;W;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-21;R1;R21-41;R1;R41-45;W;');
        Observer.Expect('3 First', 'true,K045:');
        Observer.Expect('4 Next', 'true,K044:');
        Observer.Expect('Close', 'R44;');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_N19()
    // CLAIM: page BothDesc, batch 1: rows 1 to 19; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('3 First', 'true,K019:R19;R19;C19;');
        Observer.Expect('4 Next', 'true,K018:R18;R18;C18;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_N20()
    // CLAIM: page BothDesc, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('3 First', 'true,K020:R20;R20;C20;');
        Observer.Expect('4 Next', 'true,K019:R19;R19;C19;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_N21()
    // CLAIM: page BothDesc, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-21;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K021:R21;R21;C21;');
        Observer.Expect('4 Next', 'true,K020:R20;R20;C20;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_N22()
    // CLAIM: page BothDesc, batch 1: rows 1 to 22; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-22;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-21;R1;R21-22;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K022:R22;R22;C22;');
        Observer.Expect('4 Next', 'true,K021:R21;R21;C21;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_N39()
    // CLAIM: page BothDesc, batch 1: rows 1 to 39; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-39;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-21;R1;R21-39;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K039:R39;R39;C39;');
        Observer.Expect('4 Next', 'true,K038:R38;R38;C38;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_N40()
    // CLAIM: page BothDesc, batch 1: rows 1 to 40; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-40;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-21;R1;R21-40;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K040:R40;R40;C40;');
        Observer.Expect('4 Next', 'true,K039:R39;R39;C39;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_N41()
    // CLAIM: page BothDesc, batch 1: rows 1 to 41; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-41;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-21;R1;R21-41;R1;R41;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K041:R41;R41;C41;');
        Observer.Expect('4 Next', 'true,K040:R40;R40;C40;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_N45()
    // CLAIM: page BothDesc, batch 1: rows 1 to 45; OpenEdit on a view without rows, then 1, Nothing, First, Next, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-41;R1;R1;C1;W;C_;');
        Observer.Expect('2 Nothing', ':R_;A_;a_;R1;R1-21;R1;R21-41;R1;R41-45;R1;R1;C1;W;C_;');
        Observer.Expect('3 First', 'true,K045:R45;R45;C45;');
        Observer.Expect('4 Next', 'true,K044:R44;R44;C44;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_E19()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 19; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-19;W;');
        Observer.Expect('2 Last', 'true,K001:W;W;');
        Observer.Expect('3 Previous', 'true,K002:');
        Observer.Expect('Close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_E20()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-20;W;');
        Observer.Expect('2 Last', 'true,K001:W;W;');
        Observer.Expect('3 Previous', 'true,K002:');
        Observer.Expect('Close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_E21()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;W;');
        Observer.Expect('2 Last', 'true,K001:W;W;');
        Observer.Expect('3 Previous', 'true,K002:');
        Observer.Expect('Close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_E22()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 22; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-22;W;');
        Observer.Expect('2 Last', 'true,K001:W;W;');
        Observer.Expect('3 Previous', 'true,K002:');
        Observer.Expect('Close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_E39()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 39; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-39;W;');
        Observer.Expect('2 Last', 'true,K001:W;W;');
        Observer.Expect('3 Previous', 'true,K002:');
        Observer.Expect('Close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_E40()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 40; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-40;W;');
        Observer.Expect('2 Last', 'true,K001:W;W;');
        Observer.Expect('3 Previous', 'true,K002:');
        Observer.Expect('Close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_E41()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 41; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-41;W;');
        Observer.Expect('2 Last', 'true,K001:W;W;');
        Observer.Expect('3 Previous', 'true,K002:');
        Observer.Expect('Close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure RecNewDesc_E45()
    // CLAIM: page RecNewDesc, batch 1: rows 1 to 45; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR RecNewDesc";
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
        Observer.Expect('open', ':O;W;W;');
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-41;W;');
        Observer.Expect('2 Last', 'true,K001:W;W;');
        Observer.Expect('3 Previous', 'true,K002:');
        Observer.Expect('Close', 'R2;');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_E19()
    // CLAIM: page BothDesc, batch 1: rows 1 to 19; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('2 Last', 'true,K001:W;C_;W;C_;R1;R1;C1;');
        Observer.Expect('3 Previous', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_E20()
    // CLAIM: page BothDesc, batch 1: rows 1 to 20; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('2 Last', 'true,K001:W;C_;W;C_;R1;R1;C1;');
        Observer.Expect('3 Previous', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_E21()
    // CLAIM: page BothDesc, batch 1: rows 1 to 21; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R1;C1;W;C_;');
        Observer.Expect('2 Last', 'true,K001:W;C_;W;C_;R1;R1;C1;');
        Observer.Expect('3 Previous', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_E22()
    // CLAIM: page BothDesc, batch 1: rows 1 to 22; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-22;R1;R1;C1;W;C_;');
        Observer.Expect('2 Last', 'true,K001:W;C_;W;C_;R1;R1;C1;');
        Observer.Expect('3 Previous', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_E39()
    // CLAIM: page BothDesc, batch 1: rows 1 to 39; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-39;R1;R1;C1;W;C_;');
        Observer.Expect('2 Last', 'true,K001:W;C_;W;C_;R1;R1;C1;');
        Observer.Expect('3 Previous', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_E40()
    // CLAIM: page BothDesc, batch 1: rows 1 to 40; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-40;R1;R1;C1;W;C_;');
        Observer.Expect('2 Last', 'true,K001:W;C_;W;C_;R1;R1;C1;');
        Observer.Expect('3 Previous', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_E41()
    // CLAIM: page BothDesc, batch 1: rows 1 to 41; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-41;R1;R1;C1;W;C_;');
        Observer.Expect('2 Last', 'true,K001:W;C_;W;C_;R1;R1;C1;');
        Observer.Expect('3 Previous', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;

    [Test]
    procedure BothDesc_E45()
    // CLAIM: page BothDesc, batch 1: rows 1 to 45; OpenEdit on a view without rows, then 1, Last, Previous, Close.
    var
        P: TestPage "HFR BothDesc";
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
        Observer.Expect('1 1', ':V;v;R1-21;R1;R21-41;R1;R1;C1;W;C_;');
        Observer.Expect('2 Last', 'true,K001:W;C_;W;C_;R1;R1;C1;');
        Observer.Expect('3 Previous', 'true,K002:R2;R2;C2;');
        Observer.Expect('Close', '');
        Observer.Verify();
    end;
}
