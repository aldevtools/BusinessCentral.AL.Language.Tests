// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// An assignment to Rec in an action (Note, key, both), then no page call, Update(true), Update(false) or SaveRecord.
//   Fixtures: ListHeaderFilterNewLineActionObjects.al.
// Each test: OpenEdit on a view without rows, header filter 1 (the List then shows its new, empty line below 40 rows), the steps of its
//   name, then the close. Observed after each step: NoCtl/NoteCtl:triggers that ran (R, C, W = OnAfterGetRecord, OnAfterGetCurrRecord,
//   OnNewRecord; A/a = start/end of the action; R1-20 = rows 1 to 20 in turn); db = row count;stored rows No/Batch/Note/Kind.
//   Page names: P/V/O/M = plain, view filter, view and OnOpenPage filter, marked rows; E = with OnNewRecord. N = no row triggers,
//   R, C, B = OnAfterGetRecord, OnAfterGetCurrRecord, both.
// Measured on BC 28.5, two runs with equal results.
// BC versions: 27-29

codeunit 80125 "NLA RecAssign Tests"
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
    procedure d_PN_3_Note_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNote.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNote.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', 'K001/:A_;a_/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_Note_Next()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNote, Next.
    var
        P: TestPage "NLA PN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNote.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', 'K001/:A_;a_/x;');
        Observer.Expect('3Next', 'true,K002/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_NoteUT_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNoteUT.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNoteUT.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', 'K001/:A_;a_/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_NoteUF_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNoteUF.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNoteUF.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', '/:A_;a_/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_NoteSR_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNoteSR.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNoteSR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', '/:A_;a_/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_NoteSR_Next()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNoteSR, Next.
    var
        P: TestPage "NLA PN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNoteSR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', '/:A_;a_/x;');
        Observer.Expect('3Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_Key_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKey.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKey.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', 'K003/:A_;a_Z9;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_Key_Next()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKey, Next.
    var
        P: TestPage "NLA PN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKey.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', 'K003/:A_;a_Z9;');
        Observer.Expect('3Next', 'true,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_KeyUT_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKeyUT.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKeyUT.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', 'K003/:A_;a_Z9;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_KeyUF_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKeyUF.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKeyUF.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', '/:A_;a_Z9;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_KeySR_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKeySR.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKeySR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', '/:A_;a_Z9;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_KeySR_Next()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKeySR, Next.
    var
        P: TestPage "NLA PN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKeySR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', '/:A_;a_Z9;');
        Observer.Expect('3Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_Both_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBoth.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBoth.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', 'K003/:A_;a_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_Both_Next()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBoth, Next.
    var
        P: TestPage "NLA PN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBoth.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', 'K003/:A_;a_Z9/x;');
        Observer.Expect('3Next', 'true,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_BothUT_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBothUT.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBothUT.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', 'K003/:A_;a_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_BothUF_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBothUF.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBothUF.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', '/:A_;a_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_BothSR_Read()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBothSR.
    var
        P: TestPage "NLA PN";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBothSR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', '/:A_;a_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PN_3_BothSR_Next()
    // CLAIM: page PN, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBothSR, Next.
    var
        P: TestPage "NLA PN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBothSR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;');
        Observer.Expect('1f1', '/:V;v;');
        Observer.Expect('2act', '/:A_;a_Z9/x;');
        Observer.Expect('3Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_1_Note_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:SNote.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNote.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a_/x;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_1_NoteUT_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:SNoteUT.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNoteUT.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a_/x;R1;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_1_NoteUF_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:SNoteUF.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNoteUF.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_/x;R1;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_1_NoteSR_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:SNoteSR.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNoteSR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_/x;R1;R_/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_1_Key_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:SKey.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKey.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a_Z9;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_1_KeyUT_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:SKeyUT.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKeyUT.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a_Z9;R1;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_1_KeyUF_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:SKeyUF.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKeyUF.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_Z9;R1;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_1_KeySR_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:SKeySR.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKeySR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_Z9;R1;R_Z9;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_1_Both_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:SBoth.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBoth.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a_Z9/x;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_1_BothUT_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:SBothUT.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBothUT.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a_Z9/x;R1;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_1_BothUF_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:SBothUF.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBothUF.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_Z9/x;R1;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '1');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_1_BothSR_Read()
    // CLAIM: page PB, 1 rows in the view; OpenEdit on a view without rows, then 1, act:SBothSR.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 1);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBothSR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_Z9/x;R1;R_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '2;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_Note_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNote.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNote.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a_/x;R1-3;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_Note_New()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNote, New.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNote.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a_/x;R1-3;R1;R1;C1;');
        Observer.Expect('3New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_Note_Next()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNote, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNote.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a_/x;R1-3;R1;R1;C1;');
        Observer.Expect('3Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_Note_OK()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNote, OK.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNote.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a_/x;R1-3;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_NoteUT_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNoteUT.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNoteUT.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a_/x;R1;R1-3;R1;R1;C1;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_NoteUT_Next()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNoteUT, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNoteUT.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K001/:R_;A_;a_/x;R1;R1-3;R1;R1;C1;');
        Observer.Expect('3Next', 'true,K002/:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_NoteUF_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNoteUF.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNoteUF.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_/x;R1;R1-3;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_NoteUF_Next()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNoteUF, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNoteUF.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_/x;R1;R1-3;R1;R1;C1;C_;');
        Observer.Expect('3Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_NoteSR_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNoteSR.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNoteSR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_/x;R1;R_/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_NoteSR_New()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNoteSR, New.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNoteSR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_/x;R1;R_/x;');
        Observer.Expect('3New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_NoteSR_Next()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SNoteSR, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SNoteSR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_/x;R1;R_/x;');
        Observer.Expect('3Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_Key_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKey.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKey.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K003/:R_;A_;a_Z9;R3-1;R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_Key_New()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKey, New.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKey.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K003/:R_;A_;a_Z9;R3-1;R3;R3;C3;');
        Observer.Expect('3New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_Key_Next()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKey, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKey.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K003/:R_;A_;a_Z9;R3-1;R3;R3;C3;');
        Observer.Expect('3Next', 'true,/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_Key_OK()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKey, OK.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKey.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K003/:R_;A_;a_Z9;R3-1;R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_KeyUT_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKeyUT.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKeyUT.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K003/:R_;A_;a_Z9;R3;R3-1;R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_KeyUT_Next()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKeyUT, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKeyUT.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K003/:R_;A_;a_Z9;R3;R3-1;R3;R3;C3;');
        Observer.Expect('3Next', 'true,/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_KeyUF_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKeyUF.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKeyUF.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_Z9;R1;R1-3;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_KeyUF_Next()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKeyUF, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKeyUF.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_Z9;R1;R1-3;R1;R1;C1;C_;');
        Observer.Expect('3Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_KeySR_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKeySR.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKeySR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_Z9;R3;R_Z9;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_KeySR_New()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKeySR, New.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKeySR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_Z9;R3;R_Z9;');
        Observer.Expect('3New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_KeySR_Next()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SKeySR, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SKeySR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_Z9;R3;R_Z9;');
        Observer.Expect('3Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0//0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_Both_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBoth.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBoth.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K003/:R_;A_;a_Z9/x;R3-1;R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_Both_New()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBoth, New.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBoth.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K003/:R_;A_;a_Z9/x;R3-1;R3;R3;C3;');
        Observer.Expect('3New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_Both_Next()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBoth, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBoth.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K003/:R_;A_;a_Z9/x;R3-1;R3;R3;C3;');
        Observer.Expect('3Next', 'true,/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_Both_OK()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBoth, OK.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBoth.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.OK().Invoke();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K003/:R_;A_;a_Z9/x;R3-1;R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_BothUT_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBothUT.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBothUT.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K003/:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_BothUT_Next()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBothUT, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBothUT.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', 'K003/:R_;A_;a_Z9/x;R3;R3-1;R3;R3;C3;');
        Observer.Expect('3Next', 'true,/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_BothUF_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBothUF.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBothUF.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_Z9/x;R1;R1-3;R1;R1;C1;C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_BothUF_Next()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBothUF, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBothUF.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_Z9/x;R1;R1-3;R1;R1;C1;C_;');
        Observer.Expect('3Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_BothSR_Read()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBothSR.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBothSR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_BothSR_New()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBothSR, New.
    var
        P: TestPage "NLA PB";
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBothSR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.New();
        Observer.Observe('3New', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('3New', '/:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure d_PB_3_BothSR_Next()
    // CLAIM: page PB, 3 rows in the view; OpenEdit on a view without rows, then 1, act:SBothSR, Next.
    var
        P: TestPage "NLA PB";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.SBothSR.Invoke();
        Observer.Observe('2act', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('3Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/:O;C_;C_;');
        Observer.Expect('1f1', '/:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2act', '/:R_;A_;a_Z9/x;R3;R_Z9/x;');
        Observer.Expect('3Next', 'false,/:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;Z9/0/x/0');
        Observer.Verify();
    end;
}
