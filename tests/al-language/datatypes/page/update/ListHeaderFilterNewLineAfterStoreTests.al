// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-modify-method
// Scope: in-scope
// What a call after the store does: the action stores the new line (key K001A) and then calls what the test name says.
//   b_ = no OnNewRecord, so the stored row is outside the view; b_N = OnNewRecord sets Batch, so it is inside.
// SetRank and SetBatch after SaveRecord: BC 27.5 and 29.0 show other values than 28.5, so those four tests have a version guard.
// Observed after each step: NoCtl/NoteCtl/KindCtl:triggers that ran (O = OnOpenPage, V/v = header validate, R/C = OnAfterGetRecord/CurrRecord,
//   W = OnNewRecord, A/a = start/end of the action, I = OnInsert, S = subscriber, E = table extension, R1-3 = rows 1 to 3 in turn);
//   db = row count;rows that were not seeded as No/Batch/Note/Kind.
// Fixtures: ListHeaderFilterNewLineReviewObjects.al, and "NLA Row" and "NLA Log" in ...ActionObjects.al.
// Measured on BC 27.5, 28.5 and 29.0.
// BC versions: 27-29

codeunit 80172 "NLA After Store Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "NLA Log";

    local procedure Initialize()
    var
        RowPlain: Record "NLA Row";
    begin
        RowPlain.DeleteAll();
        Log.Start();
        Observer.Discard();
    end;

    [Test]
    procedure b_SSetRank()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action BSSetRank, First, Next.
    var
        P: TestPage "NLA R B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSSetRank.Invoke();
        Observer.Observe('2BSSetRank', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BSSetRank', '//0:R_;A_;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K002//0:R1-2;R2;C2;');
        Observer.Expect('4Next', 'true,K002//0:R3-2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BSSetRank', '//0:R_;A_;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K002//0:R1-2;R2;C2;');
        Observer.Expect('4Next', 'true,//0:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure b_SSetBatch()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action BSSetBatch, First, Next.
    var
        P: TestPage "NLA R B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSSetBatch.Invoke();
        Observer.Observe('2BSSetBatch', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BSSetBatch', '//0:R_;A_;a_K001A/x;R3-1;C_;C_;C_;C_;R_K001A/x;');
        Observer.Expect('3First', 'false,//0:');
        Observer.Expect('4Next', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
#else
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BSSetBatch', '//0:R_;A_;a_K001A/x;R3;C_;C_;C_;R_K001A/x;');
        Observer.Expect('3First', 'false,//0:');
        Observer.Expect('4Next', 'false,//0:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure b_SDel()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action BSDel, First, Next.
    var
        P: TestPage "NLA R B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSDel.Invoke();
        Observer.Observe('2BSDel', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BSDel', '//0:R_;A_;a_K001A/x;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure b_SModAll()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action BSModAll, First, Next.
    var
        P: TestPage "NLA R B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSModAll.Invoke();
        Observer.Observe('2BSModAll', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BSModAll', '//0:R_;A_;a_K001A/x;R2;');
        Observer.Expect('3First', 'true,K001//7:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//7:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/7');
        Observer.Verify();
    end;

    [Test]
    procedure b_SModify()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action BSModify, First, Next.
    var
        P: TestPage "NLA R B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSModify.Invoke();
        Observer.Observe('2BSModify', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BSModify', '//0:R_;A_;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_SAgain()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action BSAgain, First, Next.
    var
        P: TestPage "NLA R B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSAgain.Invoke();
        Observer.Observe('2BSAgain', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BSAgain', '//0:R_;A_;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_SClose()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action BSClose.
    var
        P: TestPage "NLA R B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSClose.Invoke();
        Observer.Observe('2BSClose', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BSClose', 'R_;A_;a_;');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_FalseSave()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action BFalseSave, First, Next.
    var
        P: TestPage "NLA R B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BFalseSave.Invoke();
        Observer.Observe('2BFalseSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BFalseSave', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_SaveFalse()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action BSaveFalse, First, Next.
    var
        P: TestPage "NLA R B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSaveFalse.Invoke();
        Observer.Observe('2BSaveFalse', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BSaveFalse', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_SaveAssignSave()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action BSaveAssignSave, First, Next.
    var
        P: TestPage "NLA R B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSaveAssignSave.Invoke();
        Observer.Observe('2BSaveAssignSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BSaveAssignSave', '//0:R_;A_;a_K001A/y;R2;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/y/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_Insert()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action BInsert, First, Next.
    var
        P: TestPage "NLA R B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BInsert.Invoke();
        Observer.Observe('2BInsert', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BInsert', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_StoreS()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action BStoreS, First, Next.
    var
        P: TestPage "NLA R B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BStoreS.Invoke();
        Observer.Observe('2BStoreS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BStoreS', '//0:R_;A_;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_StoreU()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action BStoreU, First, Next.
    var
        P: TestPage "NLA R B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BStoreU.Invoke();
        Observer.Observe('2BStoreU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BStoreU', 'K002//0:R_;A_;a_K001A/x;R2;R2-3;R2-1;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_USetRank()
    // CLAIM: page B, 3 row(s) in the view; OpenEdit, then header filter 1, action BUSetRank, First, Next.
    var
        P: TestPage "NLA R B";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BUSetRank.Invoke();
        Observer.Observe('2BUSetRank', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '//0:O;C_;C_;');
        Observer.Expect('1f1', '//0:V;v;R1-3;R1;R1;C1;C_;');
        Observer.Expect('2BUSetRank', 'K002//0:R_;A_;a_K001A/x;R2;R2;R2;C2;');
        Observer.Expect('3First', 'true,K002//0:');
        Observer.Expect('4Next', 'true,//0:C_;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/0/x/0');
        Observer.Verify();
    end;

    [Test]
    procedure b_NSSetRank()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action BSSetRank, First, Next.
    var
        P: TestPage "NLA R BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSSetRank.Invoke();
        Observer.Observe('2BSSetRank', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BSSetRank', '/new/4:R_/new;A_/new;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K002//0:R1-2;R2;C2;');
        Observer.Expect('4Next', 'true,K002//0:R3-2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BSSetRank', '/new/4:R_/new;A_/new;a_K001A/x;R2;R_K001A/x;');
        Observer.Expect('3First', 'true,K002//0:R1-2;R2;C2;');
        Observer.Expect('4Next', 'true,/new/4:W1_K002;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure b_NSSetBatch()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action BSSetBatch, First, Next.
    var
        P: TestPage "NLA R BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSSetBatch.Invoke();
        Observer.Observe('2BSSetBatch', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
#if BC28PLUS and not BC29PLUS
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BSSetBatch', '/new/4:R_/new;A_/new;a_K001A/x;R3-1;W1_K001;C_/new;W1_K002;C_/new;W1_K003;C_/new;W1_;C_/new;R_K001A/x;');
        Observer.Expect('3First', 'false,/new/4:');
        Observer.Expect('4Next', 'false,/new/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
#else
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BSSetBatch', '/new/4:R_/new;A_/new;a_K001A/x;R3;W1_K003;C_/new;W1_K003;C_/new;W1_;C_/new;R_K001A/x;');
        Observer.Expect('3First', 'false,/new/4:');
        Observer.Expect('4Next', 'false,/new/4:');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure b_NSDel()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action BSDel, First, Next.
    var
        P: TestPage "NLA R BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSDel.Invoke();
        Observer.Observe('2BSDel', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BSDel', '/new/4:R_/new;A_/new;a_K001A/x;R2;R2;C2;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '3');
        Observer.Verify();
    end;

    [Test]
    procedure b_NSModAll()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action BSModAll, First, Next.
    var
        P: TestPage "NLA R BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSModAll.Invoke();
        Observer.Observe('2BSModAll', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BSModAll', 'K001A/x/7:R_/new;A_/new;a_K001A/x;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//7:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//7:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/7');
        Observer.Verify();
    end;

    [Test]
    procedure b_NSModify()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action BSModify, First, Next.
    var
        P: TestPage "NLA R BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSModify.Invoke();
        Observer.Observe('2BSModify', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BSModify', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NSAgain()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action BSAgain, First, Next.
    var
        P: TestPage "NLA R BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSAgain.Invoke();
        Observer.Observe('2BSAgain', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BSAgain', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NSClose()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action BSClose.
    var
        P: TestPage "NLA R BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSClose.Invoke();
        Observer.Observe('2BSClose', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BSClose', 'R_/new;A_/new;a_/new;');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NFalseSave()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action BFalseSave, First, Next.
    var
        P: TestPage "NLA R BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BFalseSave.Invoke();
        Observer.Observe('2BFalseSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BFalseSave', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NSaveFalse()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action BSaveFalse, First, Next.
    var
        P: TestPage "NLA R BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSaveFalse.Invoke();
        Observer.Observe('2BSaveFalse', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BSaveFalse', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NSaveAssignSave()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action BSaveAssignSave, First, Next.
    var
        P: TestPage "NLA R BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BSaveAssignSave.Invoke();
        Observer.Observe('2BSaveAssignSave', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BSaveAssignSave', 'K001A/y/4:R_/new;A_/new;a_K001A/y;R_K001A/y;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/y/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NInsert()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action BInsert, First, Next.
    var
        P: TestPage "NLA R BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BInsert.Invoke();
        Observer.Observe('2BInsert', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BInsert', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NStoreS()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action BStoreS, First, Next.
    var
        P: TestPage "NLA R BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BStoreS.Invoke();
        Observer.Observe('2BStoreS', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BStoreS', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K002//0:R2;R2;C2;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NStoreU()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action BStoreU, First, Next.
    var
        P: TestPage "NLA R BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BStoreU.Invoke();
        Observer.Observe('2BStoreU', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BStoreU', 'K001A/x/4:R_/new;A_/new;a_K001A/x;R_K001A/x;R_K001A/x;R2-3;R_K001A/x;R1;R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('3First', 'true,K001//0:R1;R1;C1;');
        Observer.Expect('4Next', 'true,K001A/x/4:R_K001A/x;R_K001A/x;C_K001A/x;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;

    [Test]
    procedure b_NUSetRank()
    // CLAIM: page BN, 3 row(s) in the view; OpenEdit, then header filter 1, action BUSetRank, First, Next.
    var
        P: TestPage "NLA R BN";
        Moved: Boolean;
    begin
        Initialize();
        Log.Rows(1, 1, 3);
        P.OpenEdit();
        Observer.Observe('open', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BatchCtl.SetValue(1);
        Observer.Observe('1f1', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.BUSetRank.Invoke();
        Observer.Observe('2BUSetRank', P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.First();
        Observer.Observe('3First', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        Moved := P.Next();
        Observer.Observe('4Next', Format(Moved, 0, 9) + ',' + P.NoCtl.Value() + '/' + P.NoteCtl.Value() + '/' + P.KindCtl.Value() + ':' + Log.Take());
        P.Close();
        Observer.Observe('end', Log.Take());
        Observer.Observe('db', Log.Stored());
        Observer.Expect('open', '/new/4:O;W1_;C_/new;W1_;C_/new;');
        Observer.Expect('1f1', '/new/4:V;v;R1-3;R1;R1;C1;W1_K003;C_/new;');
        Observer.Expect('2BUSetRank', 'K002//0:R_/new;A_/new;a_K001A/x;R2;R2;R2;C2;');
        Observer.Expect('3First', 'true,K002//0:');
        Observer.Expect('4Next', 'true,/new/4:W1_K002;C_/new;');
        Observer.Expect('end', '');
        Observer.Expect('db', '4;K001A/1/x/4');
        Observer.Verify();
    end;
}
