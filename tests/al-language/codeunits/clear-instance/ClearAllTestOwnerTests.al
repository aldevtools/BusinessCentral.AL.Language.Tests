// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); "CTO Entry", "CTO Line", "CTO Fmt", "CTO Leaf", "CTO Same Temp Store" and
//   "CTO TN Store" (ClearAllTempStoreObjects.al and ClearAllTempStoreTableNoStore.al); the "CTW ..." objects of these files
// Probe: written against BC 28.5 (al-runner issue 11920), observed first, then asserted. BC versions: 27, 28, 29
// Facts: ClearAll() in a test codeunit does to a codeunit held in a global what it does in an owner that is a plain,
//   Subtype Normal, TableNo or SingleInstance codeunit.
//   - The held codeunit stays the same instance. Every temporary record in it (also in arrays and nested codeunits)
//     keeps its rows and loses filters, marks, current key, descending order and record buffer. The next test method
//     sees that state.
//   - Everything else goes back to its default: scalars, lists, dictionaries, arrays, record filters and buffer,
//     codeunit array elements, RecordId, DateFormula, ErrorInfo, JsonToken, Notification, Variant, OutStream, query
//     filter, TextBuilder. RecordRef variables and RecordRef arrays are closed. Labels keep their text.
//   - A nested SingleInstance codeunit is not touched.
//   - A second holder (local, second global, setter, interface) sees the same reset. Clear() of the first variable
//     gives it a new instance; the other holder keeps the rows.
// Page variables, report variables, an open Dialog and ClearAll in a handler: ClearAllVariableTests.al and
//   ClearAllHandlerTests.al. Not measured: a page or report as owner, ClearAll while the store runs.

codeunit 62631 "CTW A Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTW A Store";
        Cnt: Integer;

    [Test]
    procedure OwnInsert()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW]');
        O.Verify();
    end;

    [Test]
    procedure VarParamInsert()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        Store.InsertByOther();
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=3 all=4 filt=Mode: 0 marked=1 key=Txt asc=No buf=20/VAR] cnt=7');
        O.Expect('after', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Expect('added', 'e[rows=5 all=5 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW]');
        O.Verify();
    end;

    [Test]
    procedure Twice()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW]');
        O.Verify();
    end;

    [Test]
    procedure ClearFillClear()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        ClearAll();
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW]');
        O.Verify();
    end;

    [Test]
    procedure EmptyStore()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(false);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=0 all=0 filt=Mode: 0 marked=0 key=Txt asc=No buf=77/BUF] cnt=7');
        O.Expect('after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Expect('added', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW]');
        O.Verify();
    end;

    [Test]
    procedure InLocal()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        DoClear();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW]');
        O.Verify();
    end;

    [Test]
    procedure ClearVar()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        Clear(Store);
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cnt=7');
        O.Expect('after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=7');
        O.Expect('added', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW]');
        O.Verify();
    end;

    [Test]
    procedure NextSeed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        ClearAll();
        O.Observe('seed', Store.State() + ' cnt=' + Format(Cnt));
        O.Expect('seed', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Verify();
    end;

    [Test]
    procedure NextRead()
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('next', Store.State() + ' cnt=' + Format(Cnt));
        O.Expect('next', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Verify();
    end;

    [Test]
    procedure PlainOwner()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW A Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('before', B);
        O.Observe('after', A);
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Verify();
    end;

    local procedure DoClear()
    begin
        ClearAll();
    end;
}

codeunit 62632 "CTW B Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTO Same Temp Store";
        Cnt: Integer;

    [Test]
    procedure InTest()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'a[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] b[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] cnt=7');
        O.Expect('after', 'a[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Expect('added', 'a[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] b[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW]');
        O.Verify();
    end;

    [Test]
    procedure InLocal()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        DoClear();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'a[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] b[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] cnt=7');
        O.Expect('after', 'a[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Expect('added', 'a[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] b[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW]');
        O.Verify();
    end;

    local procedure DoClear()
    begin
        ClearAll();
    end;
}

codeunit 62634 "CTW C Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTW C Store";
        Cnt: Integer;

    [Test]
    procedure InTest()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] lbl=cmt,lck,max,cl,plain');
        O.Verify();
    end;

    [Test]
    procedure InLocal()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        DoClear();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] lbl=cmt,lck,max,cl,plain');
        O.Verify();
    end;

    [Test]
    procedure ClearVar()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        Clear(Store);
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain cnt=7');
        O.Expect('after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain cnt=7');
        O.Expect('added', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] lbl=cmt,lck,max,cl,plain');
        O.Verify();
    end;

    [Test]
    procedure NextSeed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        ClearAll();
        O.Observe('seed', Store.State() + ' cnt=' + Format(Cnt));
        O.Expect('seed', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain cnt=0');
        O.Verify();
    end;

    [Test]
    procedure NextRead()
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('next', Store.State() + ' cnt=' + Format(Cnt));
        O.Expect('next', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain cnt=0');
        O.Verify();
    end;

    [Test]
    procedure PlainOwner()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW C Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('before', B);
        O.Observe('after', A);
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain cnt=0');
        O.Verify();
    end;

    local procedure DoClear()
    begin
        ClearAll();
    end;
}

codeunit 62635 "CTW D Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTW D Store";
        Cnt: Integer;

    [Test]
    procedure InTest()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] sub=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] sub=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] sub=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0');
        O.Verify();
    end;

    [Test]
    procedure InLocal()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        DoClear();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] sub=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] sub=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] sub=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0');
        O.Verify();
    end;

    [Test]
    procedure ClearVar()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        Clear(Store);
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] sub=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] sub=[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0 cnt=7');
        O.Expect('added', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] sub=[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0');
        O.Verify();
    end;

    [Test]
    procedure NextSeed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        ClearAll();
        O.Observe('seed', Store.State() + ' cnt=' + Format(Cnt));
        O.Expect('seed', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] sub=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0 cnt=0');
        O.Verify();
    end;

    [Test]
    procedure NextRead()
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('next', Store.State() + ' cnt=' + Format(Cnt));
        O.Expect('next', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] sub=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0 cnt=0');
        O.Verify();
    end;

    local procedure DoClear()
    begin
        ClearAll();
    end;
}

codeunit 62637 "CTW E1 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTW E1 Store";
        Cnt: Integer;

    [Test]
    procedure InTest()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0');
        O.Verify();
    end;

    [Test]
    procedure InLocal()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        DoClear();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0');
        O.Verify();
    end;

    [Test]
    procedure ClearVar()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        Clear(Store);
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0 cnt=7');
        O.Expect('added', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0');
        O.Verify();
    end;

    [Test]
    procedure NextSeed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        ClearAll();
        O.Observe('seed', Store.State() + ' cnt=' + Format(Cnt));
        O.Expect('seed', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0 cnt=0');
        O.Verify();
    end;

    [Test]
    procedure NextRead()
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('next', Store.State() + ' cnt=' + Format(Cnt));
        O.Expect('next', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0 cnt=0');
        O.Verify();
    end;

    [Test]
    procedure Twice()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0');
        O.Verify();
    end;

    [Test]
    procedure PlainOwner()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW E Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('before', B);
        O.Observe('after', A);
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0 cnt=0');
        O.Verify();
    end;

    local procedure DoClear()
    begin
        ClearAll();
    end;
}

codeunit 62638 "CTW E2 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTW E2 Store";
        Cnt: Integer;

    [Test]
    procedure InTest()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] via=[n=3 si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] via=[n=0 si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] via=[n=0 si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0');
        O.Verify();
    end;

    [Test]
    procedure InLocal()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        DoClear();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] via=[n=3 si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] via=[n=0 si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] via=[n=0 si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0');
        O.Verify();
    end;

    [Test]
    procedure ClearVar()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        Clear(Store);
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] via=[n=3 si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] via=[n=0 si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0 cnt=7');
        O.Expect('added', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] via=[n=0 si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0');
        O.Verify();
    end;

    [Test]
    procedure NextSeed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        ClearAll();
        O.Observe('seed', Store.State() + ' cnt=' + Format(Cnt));
        O.Expect('seed', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] via=[n=0 si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0 cnt=0');
        O.Verify();
    end;

    [Test]
    procedure NextRead()
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('next', Store.State() + ' cnt=' + Format(Cnt));
        O.Expect('next', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] via=[n=0 si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0 cnt=0');
        O.Verify();
    end;

    [Test]
    procedure Twice()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] via=[n=3 si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] via=[n=0 si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] via=[n=0 si=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]] fresh=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=0');
        O.Verify();
    end;

    local procedure DoClear()
    begin
        ClearAll();
    end;
}

codeunit 62640 "CTW F Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTW F Store";
        Cnt: Integer;

    [Test]
    procedure InTest()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] li=1,1,1,1,1 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] li=0,0,0,0,0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] li=0,0,0,0,0');
        O.Verify();
    end;

    [Test]
    procedure InLocal()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        DoClear();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] li=1,1,1,1,1 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] li=0,0,0,0,0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] li=0,0,0,0,0');
        O.Verify();
    end;

    [Test]
    procedure ClearVar()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        Clear(Store);
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] li=1,1,1,1,1 cnt=7');
        O.Expect('after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] li=0,0,0,0,0 cnt=7');
        O.Expect('added', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] li=0,0,0,0,0');
        O.Verify();
    end;

    [Test]
    procedure PlainOwner()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW F Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('before', B);
        O.Observe('after', A);
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] li=1,1,1,1,1 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] li=0,0,0,0,0 cnt=0');
        O.Verify();
    end;

    local procedure DoClear()
    begin
        ClearAll();
    end;
}

codeunit 62642 "CTW G Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTW G Store";
        Cnt: Integer;

    [Test]
    procedure InTest()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] dec=1.5 cod=ABC bol=Yes txt=txt rec=Qty: 5/LN tarr=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] i22=8 cu=6 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] dec=0 cod= bol=No txt= rec=/ tarr=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] i22=0 cu=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] dec=0 cod= bol=No txt= rec=/ tarr=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] i22=0 cu=0');
        O.Verify();
    end;

    [Test]
    procedure InLocal()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        DoClear();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] dec=1.5 cod=ABC bol=Yes txt=txt rec=Qty: 5/LN tarr=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] i22=8 cu=6 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] dec=0 cod= bol=No txt= rec=/ tarr=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] i22=0 cu=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] dec=0 cod= bol=No txt= rec=/ tarr=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] i22=0 cu=0');
        O.Verify();
    end;

    [Test]
    procedure ClearVar()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        Clear(Store);
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] dec=1.5 cod=ABC bol=Yes txt=txt rec=Qty: 5/LN tarr=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] i22=8 cu=6 cnt=7');
        O.Expect('after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] dec=0 cod= bol=No txt= rec=/ tarr=[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] i22=0 cu=0 cnt=7');
        O.Expect('added', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] dec=0 cod= bol=No txt= rec=/ tarr=[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] i22=0 cu=0');
        O.Verify();
    end;

    [Test]
    procedure PlainOwner()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW G Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('before', B);
        O.Observe('after', A);
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] dec=1.5 cod=ABC bol=Yes txt=txt rec=Qty: 5/LN tarr=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] i22=8 cu=6 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] dec=0 cod= bol=No txt= rec=/ tarr=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] i22=0 cu=0 cnt=0');
        O.Verify();
    end;

    local procedure DoClear()
    begin
        ClearAll();
    end;
}

codeunit 62645 "CTW GR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTW GR Store";
        Cnt: Integer;

    [Test]
    procedure InTest()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] rr=88020:2:;62600:0:K: K;closed cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] rr=closed;closed;closed cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] rr=closed;closed;closed');
        O.Verify();
    end;

    [Test]
    procedure InLocal()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        DoClear();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] rr=88020:2:;62600:0:K: K;closed cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] rr=closed;closed;closed cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] rr=closed;closed;closed');
        O.Verify();
    end;

    [Test]
    procedure ClearVar()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        Clear(Store);
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] rr=88020:2:;62600:0:K: K;closed cnt=7');
        O.Expect('after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] rr=closed;closed;closed cnt=7');
        O.Expect('added', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] rr=closed;closed;closed');
        O.Verify();
    end;

    [Test]
    procedure NextSeed()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        ClearAll();
        O.Observe('seed', Store.State() + ' cnt=' + Format(Cnt));
        O.Expect('seed', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] rr=closed;closed;closed cnt=0');
        O.Verify();
    end;

    [Test]
    procedure NextRead()
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('next', Store.State() + ' cnt=' + Format(Cnt));
        O.Expect('next', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] rr=closed;closed;closed cnt=0');
        O.Verify();
    end;

    [Test]
    procedure PlainOwner()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW GR Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('before', B);
        O.Observe('after', A);
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] rr=88020:2:;62600:0:K: K;closed cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] rr=closed;closed;closed cnt=0');
        O.Verify();
    end;

    local procedure DoClear()
    begin
        ClearAll();
    end;
}

codeunit 62647 "CTW H Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTW H Store";
        Cnt: Integer;

    [Test]
    procedure InTest()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] rid=CTW Setup: RID df=1D ei=boom jt={"a":1} nt=note v=42 out=ok blob=1 qr=K rrs=62600 tb=tb cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] rid= df= ei= jt=null nt= v= out=err blob=1 qr= rrs=0 tb= cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] rid= df= ei= jt=null nt= v= out=err blob=1 qr= rrs=0 tb=');
        O.Verify();
    end;

    [Test]
    procedure InLocal()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        DoClear();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] rid=CTW Setup: RID df=1D ei=boom jt={"a":1} nt=note v=42 out=ok blob=1 qr=K rrs=62600 tb=tb cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] rid= df= ei= jt=null nt= v= out=err blob=1 qr= rrs=0 tb= cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] rid= df= ei= jt=null nt= v= out=err blob=1 qr= rrs=0 tb=');
        O.Verify();
    end;

    [Test]
    procedure ClearVar()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        Clear(Store);
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] rid=CTW Setup: RID df=1D ei=boom jt={"a":1} nt=note v=42 out=ok blob=1 qr=K rrs=62600 tb=tb cnt=7');
        O.Expect('after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] rid= df= ei= jt=null nt= v= out=err blob=0 qr= rrs=0 tb= cnt=7');
        O.Expect('added', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] rid= df= ei= jt=null nt= v= out=err blob=0 qr= rrs=0 tb=');
        O.Verify();
    end;

    [Test]
    procedure PlainOwner()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW H Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('before', B);
        O.Observe('after', A);
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] rid=CTW Setup: RID df=1D ei=boom jt={"a":1} nt=note v=42 out=ok blob=1 qr=K rrs=62600 tb=tb cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] rid= df= ei= jt=null nt= v= out=err blob=1 qr= rrs=0 tb= cnt=0');
        O.Verify();
    end;

    local procedure DoClear()
    begin
        ClearAll();
    end;
}

codeunit 62648 "CTW I Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTO TN Store";
        Cnt: Integer;

    [Test]
    procedure InTest()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'a[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] b[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] line=Qty: 5/LN/BUF leaf=4 num=5 flag=Yes amt=1.5 cde=ABC lbl=kept cnt=7');
        O.Expect('after', 'a[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] line=// leaf=0 num=0 flag=No amt=0 cde= lbl=kept cnt=0');
        O.Expect('added', 'a[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] b[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] line=// leaf=0 num=0 flag=No amt=0 cde= lbl=kept');
        O.Verify();
    end;

    [Test]
    procedure InLocal()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        DoClear();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'a[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] b[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] line=Qty: 5/LN/BUF leaf=4 num=5 flag=Yes amt=1.5 cde=ABC lbl=kept cnt=7');
        O.Expect('after', 'a[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] line=// leaf=0 num=0 flag=No amt=0 cde= lbl=kept cnt=0');
        O.Expect('added', 'a[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] b[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] line=// leaf=0 num=0 flag=No amt=0 cde= lbl=kept');
        O.Verify();
    end;

    [Test]
    procedure FilledByOnRun()
    var
        O: Codeunit "Probe Observer";
        Entry: Record "CTO Entry";
    begin
        Store.Prepare(true);
        Cnt := 7;
        Entry.Mode := 1;
        Store.Run(Entry);
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'a[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] b[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] line=Qty: 5/LN/BUF leaf=4 num=5 flag=Yes amt=1.5 cde=ABC lbl=kept cnt=7');
        O.Expect('after', 'a[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] line=// leaf=0 num=0 flag=No amt=0 cde= lbl=kept cnt=0');
        O.Expect('added', 'a[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] b[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] line=// leaf=0 num=0 flag=No amt=0 cde= lbl=kept');
        O.Verify();
    end;

    [Test]
    procedure ClearVar()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        Clear(Store);
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'a[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] b[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] line=Qty: 5/LN/BUF leaf=4 num=5 flag=Yes amt=1.5 cde=ABC lbl=kept cnt=7');
        O.Expect('after', 'a[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] b[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] line=// leaf=0 num=0 flag=No amt=0 cde= lbl=kept cnt=7');
        O.Expect('added', 'a[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] b[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] line=// leaf=0 num=0 flag=No amt=0 cde= lbl=kept');
        O.Verify();
    end;

    local procedure DoClear()
    begin
        ClearAll();
    end;
}

codeunit 62649 "CTW IN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTW IN Store";
        Cnt: Integer;

    [Test]
    procedure InTest()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] tn=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] tn=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] tn=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0');
        O.Verify();
    end;

    [Test]
    procedure InLocal()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        DoClear();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] tn=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] tn=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] tn=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0');
        O.Verify();
    end;

    [Test]
    procedure ClearVar()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        Clear(Store);
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] tn=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 cnt=7');
        O.Expect('after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] tn=[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0 cnt=7');
        O.Expect('added', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] tn=[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0');
        O.Verify();
    end;

    local procedure DoClear()
    begin
        ClearAll();
    end;
}

codeunit 62650 "CTW JC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTW JC Store";
        Cnt: Integer;

    [Test]
    procedure InTest()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cyc=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4 nxt=7] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cyc=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0 nxt=0] num=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] cyc=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0 nxt=0] num=0');
        O.Verify();
    end;

    [Test]
    procedure InLocal()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        DoClear();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cyc=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4 nxt=7] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cyc=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0 nxt=0] num=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] cyc=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0 nxt=0] num=0');
        O.Verify();
    end;

    [Test]
    procedure ClearVar()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        Clear(Store);
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] cyc=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4 nxt=7] num=5 cnt=7');
        O.Expect('after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] cyc=[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0 nxt=0] num=0 cnt=7');
        O.Expect('added', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] cyc=[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0 nxt=0] num=0');
        O.Verify();
    end;

    local procedure DoClear()
    begin
        ClearAll();
    end;
}

codeunit 62651 "CTW JD Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Store: Codeunit "CTW JD Store";
        Cnt: Integer;

    [Test]
    procedure InTest()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        ClearAll();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] deep=[n=1[n=2[n=3[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]]]] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] deep=[n=0[n=0[n=0[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0]]]] num=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] deep=[n=0[n=0[n=0[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0]]]] num=0');
        O.Verify();
    end;

    [Test]
    procedure InLocal()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        DoClear();
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] deep=[n=1[n=2[n=3[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]]]] num=5 cnt=7');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] deep=[n=0[n=0[n=0[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0]]]] num=0 cnt=0');
        O.Expect('added', 'e[rows=4 all=4 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] deep=[n=0[n=0[n=0[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0]]]] num=0');
        O.Verify();
    end;

    [Test]
    procedure ClearVar()
    var
        O: Codeunit "Probe Observer";
    begin
        Store.Prepare(true);
        Cnt := 7;
        O.Observe('before', Store.State() + ' cnt=' + Format(Cnt));
        Clear(Store);
        O.Observe('after', Store.State() + ' cnt=' + Format(Cnt));
        Store.AddAfter();
        O.Observe('added', Store.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] deep=[n=1[n=2[n=3[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]]]] num=5 cnt=7');
        O.Expect('after', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] deep=[n=0[n=0[n=0[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0]]]] num=0 cnt=7');
        O.Expect('added', 'e[rows=1 all=1 filt= marked=0 key=Entry No. asc=Yes buf=10/NEW] deep=[n=0[n=0[n=0[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0]]]] num=0');
        O.Verify();
    end;

    local procedure DoClear()
    begin
        ClearAll();
    end;
}

codeunit 62653 "CTW K Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cnt: Integer;
        StoreA: Codeunit "CTW KA Store";
        SecondA: Codeunit "CTW KA Store";
        StoreC: Codeunit "CTW KC Store";
        SecondC: Codeunit "CTW KC Store";
        GI: Interface "CTW IState";
        GT: Record "CTO Entry" temporary;

    [Test]
    procedure LocalCopyA()
    var
        O: Codeunit "Probe Observer";
        Other: Codeunit "CTW KA Store";
    begin
        StoreA.Prepare(true);
        Cnt := 7;
        Other := StoreA;
        O.Observe('before', StoreA.State() + ' // ' + Other.State());
        ClearAll();
        O.Observe('after', StoreA.State() + ' // ' + Other.State() + ' cnt=' + Format(Cnt));
        Clear(StoreA);
        O.Observe('cleared', StoreA.State() + ' // ' + Other.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] // e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF]');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Expect('cleared', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/]');
        O.Verify();
    end;

    [Test]
    procedure GlobalCopyA()
    var
        O: Codeunit "Probe Observer";
    begin
        StoreA.Prepare(true);
        Cnt := 7;
        SecondA := StoreA;
        O.Observe('before', StoreA.State() + ' // ' + SecondA.State());
        ClearAll();
        O.Observe('after', StoreA.State() + ' // ' + SecondA.State() + ' cnt=' + Format(Cnt));
        Clear(StoreA);
        O.Observe('cleared', StoreA.State() + ' // ' + SecondA.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] // e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF]');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Expect('cleared', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/]');
        O.Verify();
    end;

    [Test]
    procedure SetterA()
    var
        O: Codeunit "Probe Observer";
        H: Codeunit "CTW Holder";
    begin
        StoreA.Prepare(true);
        Cnt := 7;
        H.SetA(StoreA);
        O.Observe('before', StoreA.State() + ' // ' + H.StateA());
        ClearAll();
        O.Observe('after', StoreA.State() + ' // ' + H.StateA() + ' cnt=' + Format(Cnt));
        Clear(StoreA);
        O.Observe('cleared', StoreA.State() + ' // ' + H.StateA());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] // e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF]');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Expect('cleared', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/]');
        O.Verify();
    end;

    [Test]
    procedure IfaceLocalA()
    var
        O: Codeunit "Probe Observer";
        I: Interface "CTW IState";
    begin
        StoreA.Prepare(true);
        Cnt := 7;
        I := StoreA;
        O.Observe('before', StoreA.State() + ' // ' + I.State());
        ClearAll();
        O.Observe('after', StoreA.State() + ' // ' + I.State() + ' cnt=' + Format(Cnt));
        Clear(StoreA);
        O.Observe('cleared', StoreA.State() + ' // ' + I.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] // e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF]');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Expect('cleared', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/]');
        O.Verify();
    end;

    [Test]
    procedure IfaceGlobalA()
    var
        O: Codeunit "Probe Observer";
    begin
        StoreA.Prepare(true);
        Cnt := 7;
        GI := StoreA;
        O.Observe('before', StoreA.State() + ' // ' + GI.State());
        ClearAll();
        O.Observe('after', StoreA.State() + ' // ' + GI.State() + ' cnt=' + Format(Cnt));
        Clear(StoreA);
        O.Observe('cleared', StoreA.State() + ' // ' + GI.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] // e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF]');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] cnt=0');
        O.Expect('cleared', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/]');
        O.Verify();
    end;

    [Test]
    procedure ShareLocalA()
    var
        O: Codeunit "Probe Observer";
        T: Record "CTO Entry" temporary;
        Fmt: Codeunit "CTO Fmt";
    begin
        StoreA.Prepare(true);
        StoreA.Share(T);
        T.SetRange(Mode, 0);
        O.Observe('before', StoreA.State() + ' // ' + Fmt.EntryState(T));
        ClearAll();
        O.Observe('after', StoreA.State() + ' // ' + Fmt.EntryState(T));
        Clear(StoreA);
        O.Observe('cleared', StoreA.State() + ' // ' + Fmt.EntryState(T));
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] // rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] // rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF');
        O.Expect('cleared', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] // rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF');
        O.Verify();
    end;

    [Test]
    procedure ShareGlobalA()
    var
        O: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
    begin
        GT.Reset();
        StoreA.Prepare(true);
        StoreA.Share(GT);
        GT.SetRange(Mode, 0);
        O.Observe('before', StoreA.State() + ' // ' + Fmt.EntryState(GT));
        ClearAll();
        O.Observe('after', StoreA.State() + ' // ' + Fmt.EntryState(GT));
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] // rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] // rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/');
        O.Verify();
    end;

    [Test]
    procedure LocalCopyC()
    var
        O: Codeunit "Probe Observer";
        Other: Codeunit "CTW KC Store";
    begin
        StoreC.Prepare(true);
        Cnt := 7;
        Other := StoreC;
        O.Observe('before', StoreC.State() + ' // ' + Other.State());
        ClearAll();
        O.Observe('after', StoreC.State() + ' // ' + Other.State() + ' cnt=' + Format(Cnt));
        Clear(StoreC);
        O.Observe('cleared', StoreC.State() + ' // ' + Other.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain // e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain cnt=0');
        O.Expect('cleared', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain');
        O.Verify();
    end;

    [Test]
    procedure GlobalCopyC()
    var
        O: Codeunit "Probe Observer";
    begin
        StoreC.Prepare(true);
        Cnt := 7;
        SecondC := StoreC;
        O.Observe('before', StoreC.State() + ' // ' + SecondC.State());
        ClearAll();
        O.Observe('after', StoreC.State() + ' // ' + SecondC.State() + ' cnt=' + Format(Cnt));
        Clear(StoreC);
        O.Observe('cleared', StoreC.State() + ' // ' + SecondC.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain // e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain cnt=0');
        O.Expect('cleared', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain');
        O.Verify();
    end;

    [Test]
    procedure SetterC()
    var
        O: Codeunit "Probe Observer";
        H: Codeunit "CTW Holder";
    begin
        StoreC.Prepare(true);
        Cnt := 7;
        H.SetC(StoreC);
        O.Observe('before', StoreC.State() + ' // ' + H.StateC());
        ClearAll();
        O.Observe('after', StoreC.State() + ' // ' + H.StateC() + ' cnt=' + Format(Cnt));
        Clear(StoreC);
        O.Observe('cleared', StoreC.State() + ' // ' + H.StateC());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain // e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain cnt=0');
        O.Expect('cleared', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain');
        O.Verify();
    end;

    [Test]
    procedure IfaceLocalC()
    var
        O: Codeunit "Probe Observer";
        I: Interface "CTW IState";
    begin
        StoreC.Prepare(true);
        Cnt := 7;
        I := StoreC;
        O.Observe('before', StoreC.State() + ' // ' + I.State());
        ClearAll();
        O.Observe('after', StoreC.State() + ' // ' + I.State() + ' cnt=' + Format(Cnt));
        Clear(StoreC);
        O.Observe('cleared', StoreC.State() + ' // ' + I.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain // e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain cnt=0');
        O.Expect('cleared', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain');
        O.Verify();
    end;

    [Test]
    procedure IfaceGlobalC()
    var
        O: Codeunit "Probe Observer";
    begin
        StoreC.Prepare(true);
        Cnt := 7;
        GI := StoreC;
        O.Observe('before', StoreC.State() + ' // ' + GI.State());
        ClearAll();
        O.Observe('after', StoreC.State() + ' // ' + GI.State() + ' cnt=' + Format(Cnt));
        Clear(StoreC);
        O.Observe('cleared', StoreC.State() + ' // ' + GI.State());
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain // e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain cnt=0');
        O.Expect('cleared', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain // e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain');
        O.Verify();
    end;

    [Test]
    procedure ShareLocalC()
    var
        O: Codeunit "Probe Observer";
        T: Record "CTO Entry" temporary;
        Fmt: Codeunit "CTO Fmt";
    begin
        StoreC.Prepare(true);
        StoreC.Share(T);
        T.SetRange(Mode, 0);
        O.Observe('before', StoreC.State() + ' // ' + Fmt.EntryState(T));
        ClearAll();
        O.Observe('after', StoreC.State() + ' // ' + Fmt.EntryState(T));
        Clear(StoreC);
        O.Observe('cleared', StoreC.State() + ' // ' + Fmt.EntryState(T));
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain // rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain // rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF');
        O.Expect('cleared', 'e[rows=0 all=0 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain // rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF');
        O.Verify();
    end;

    [Test]
    procedure ShareGlobalC()
    var
        O: Codeunit "Probe Observer";
        Fmt: Codeunit "CTO Fmt";
    begin
        GT.Reset();
        StoreC.Prepare(true);
        StoreC.Share(GT);
        GT.SetRange(Mode, 0);
        O.Observe('before', StoreC.State() + ' // ' + Fmt.EntryState(GT));
        ClearAll();
        O.Observe('after', StoreC.State() + ' // ' + Fmt.EntryState(GT));
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain // rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF');
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain // rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/');
        O.Verify();
    end;
}

codeunit 62655 "CTW L Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Storage: Codeunit "CTW Setup Storage";

    [Test]
    procedure SaveAgain()
    var
        O: Codeunit "Probe Observer";
        S: Record "CTW Setup";
    begin
        Clear(Storage);
        S.DeleteAll();
        S.Val := 1;
        S.Insert();
        Storage.Save(Database::"CTW Setup");
        O.Observe('saved', Storage.State());
        ClearAll();
        O.Observe('after', Storage.State());
        if TrySave() then
            O.Observe('again', 'ok')
        else
            O.ObserveError('again');
        O.Observe('then', Storage.State());
        O.Expect('saved', 'stored=1 rr=62600:1 rr=closed');
        O.Expect('after', 'stored=1 rr=closed rr=closed');
        O.Expect('again|text', 'Table 62600 already added to backup');
        O.Expect('again|code', 'Dialog');
        O.Expect('then', 'stored=1 rr=closed rr=closed');
        O.Verify();
    end;

    [Test]
    procedure Restore()
    var
        O: Codeunit "Probe Observer";
        S: Record "CTW Setup";
    begin
        Clear(Storage);
        S.DeleteAll();
        S.Val := 1;
        S.Insert();
        Storage.Save(Database::"CTW Setup");
        ClearAll();
        O.Observe('after', Storage.State());
        S.Get();
        S.Val := 2;
        S.Modify();
        if TryRestore() then
            O.Observe('restore', 'ok')
        else
            O.ObserveError('restore');
        S.Get();
        O.Observe('val', Format(S.Val));
        O.Expect('after', 'stored=1 rr=closed rr=closed');
        O.Expect('restore|text', 'The record is not open.');
        O.Expect('restore|code', 'RecordNotOpened');
        O.Expect('val', '2');
        O.Verify();
    end;

    [Test]
    procedure NextSeed()
    var
        O: Codeunit "Probe Observer";
        S: Record "CTW Setup";
    begin
        Clear(Storage);
        S.DeleteAll();
        S.Val := 1;
        S.Insert();
        Storage.Save(Database::"CTW Setup");
        ClearAll();
        O.Observe('seed', Storage.State());
        O.Expect('seed', 'stored=1 rr=closed rr=closed');
        O.Verify();
    end;

    [Test]
    procedure NextRead()
    var
        O: Codeunit "Probe Observer";
        S: Record "CTW Setup";
    begin
        O.Observe('next', Storage.State());
        if TryRestore() then
            O.Observe('restore', 'ok')
        else
            O.ObserveError('restore');
        O.Expect('next', 'stored=1 rr=closed rr=closed');
        O.Expect('restore|text', 'The record is not open.');
        O.Expect('restore|code', 'RecordNotOpened');
        O.Verify();
    end;

    [TryFunction]
    local procedure TrySave()
    begin
        Storage.Save(Database::"CTW Setup");
    end;

    [TryFunction]
    local procedure TryRestore()
    begin
        Storage.Restore();
    end;
}

codeunit 62658 "CTW M Plain Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Before()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW M Plain Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('before', B);
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain sub=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 li=1,1,1,1,1 dec=1.5 cod=ABC bol=Yes txt=txt rec=Qty: 5/LN tarr=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] i22=8 cu=6 rr=88020:2:;62600:0:K: K;closed rid=CTW Setup: RID df=1D ei=boom jt={"a":1} nt=note v=42 out=ok blob=1 qr=K rrs=62600 tb=tb tn=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] deep=[n=1[n=2[n=3[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]]]] cnt=7');
        O.Verify();
    end;

    [Test]
    procedure After()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW M Plain Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('after', A);
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain sub=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0 li=0,0,0,0,0 dec=0 cod= bol=No txt= rec=/ tarr=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] i22=0 cu=0 rr=closed;closed;closed rid= df= ei= jt=null nt= v= out=err blob=1 qr= rrs=0 tb= tn=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] deep=[n=0[n=0[n=0[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0]]]] cnt=0');
        O.Verify();
    end;
}

codeunit 62660 "CTW M Normal Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Before()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW M Normal Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('before', B);
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain sub=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 li=1,1,1,1,1 dec=1.5 cod=ABC bol=Yes txt=txt rec=Qty: 5/LN tarr=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] i22=8 cu=6 rr=88020:2:;62600:0:K: K;closed rid=CTW Setup: RID df=1D ei=boom jt={"a":1} nt=note v=42 out=ok blob=1 qr=K rrs=62600 tb=tb tn=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] deep=[n=1[n=2[n=3[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]]]] cnt=7');
        O.Verify();
    end;

    [Test]
    procedure After()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW M Normal Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('after', A);
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain sub=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0 li=0,0,0,0,0 dec=0 cod= bol=No txt= rec=/ tarr=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] i22=0 cu=0 rr=closed;closed;closed rid= df= ei= jt=null nt= v= out=err blob=1 qr= rrs=0 tb= tn=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] deep=[n=0[n=0[n=0[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0]]]] cnt=0');
        O.Verify();
    end;
}

codeunit 62663 "CTW M TableNo Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Before()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW M TableNo Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('before', B);
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain sub=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 li=1,1,1,1,1 dec=1.5 cod=ABC bol=Yes txt=txt rec=Qty: 5/LN tarr=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] i22=8 cu=6 rr=88020:2:;62600:0:K: K;closed rid=CTW Setup: RID df=1D ei=boom jt={"a":1} nt=note v=42 out=ok blob=1 qr=K rrs=62600 tb=tb tn=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] deep=[n=1[n=2[n=3[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]]]] cnt=7');
        O.Verify();
    end;

    [Test]
    procedure After()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW M TableNo Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('after', A);
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain sub=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0 li=0,0,0,0,0 dec=0 cod= bol=No txt= rec=/ tarr=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] i22=0 cu=0 rr=closed;closed;closed rid= df= ei= jt=null nt= v= out=err blob=1 qr= rrs=0 tb= tn=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] deep=[n=0[n=0[n=0[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0]]]] cnt=0');
        O.Verify();
    end;
}

codeunit 62665 "CTW M SI Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Before()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW M SI Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('before', B);
        O.Expect('before', 'e[rows=2 all=3 filt=Mode: 0 marked=1 key=Txt asc=No buf=2/BUF] lbl=cmt,lck,max,cl,plain sub=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] num=5 li=1,1,1,1,1 dec=1.5 cod=ABC bol=Yes txt=txt rec=Qty: 5/LN tarr=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF] i22=8 cu=6 rr=88020:2:;62600:0:K: K;closed rid=CTW Setup: RID df=1D ei=boom jt={"a":1} nt=note v=42 out=ok blob=1 qr=K rrs=62600 tb=tb tn=[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4] deep=[n=1[n=2[n=3[rows=1 all=2 filt=Mode: 0 marked=1 key=Txt asc=No buf=1/BUF n=4]]]] cnt=7');
        O.Verify();
    end;

    [Test]
    procedure After()
    var
        O: Codeunit "Probe Observer";
        Own: Codeunit "CTW M SI Owner";
        B: Text;
        A: Text;
    begin
        Own.Go(B, A);
        O.Observe('after', A);
        O.Expect('after', 'e[rows=3 all=3 filt= marked=0 key=Entry No. asc=Yes buf=0/] lbl=cmt,lck,max,cl,plain sub=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] num=0 li=0,0,0,0,0 dec=0 cod= bol=No txt= rec=/ tarr=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/] i22=0 cu=0 rr=closed;closed;closed rid= df= ei= jt=null nt= v= out=err blob=1 qr= rrs=0 tb= tn=[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0] deep=[n=0[n=0[n=0[rows=2 all=2 filt= marked=0 key=Entry No. asc=Yes buf=0/ n=0]]]] cnt=0');
        O.Verify();
    end;
}
