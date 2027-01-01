// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-transferfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables of cross-app fixture A (TrsXaObjects.al, TrsXaKeys.al: ids 50330-50347 and 85180-85187) and the table
//   extensions of fixture B (TrsXbExtensions.al, TrsXbKeyExtensions.al: ids 50930-50947 and 85188-85195)
// Area: TransferFields of a removed Code[10] source field into a live Code[20] field of the same number, the cells
//   TransferFieldsRemovedState.al ("REC TRS State Tests") does not have: primary keys of another type, length and number of fields; a
//   target read by FindFirst, FindLast, FindSet or Next, after Modify, Delete or Rename, partly loaded, read before a Commit or before
//   another variable writes its row, or in another company; a source read by GetBySystemId, a marked read, a locked read or in another
//   company. The live target field holds a value of its own before every call.
// A reading is key=<key of the target, or whether it is the source's> name=<Name> keep=<Keep> live=<the live field>.
// Measured by corpus CI, the same on BC 27.5, 28.5 and 29.0, as of commit 471c89674: every reading. As in "REC TRS State Tests" (187 cells),
//   the call raises nothing, the key and the normal fields are copied, the live field keeps the value it had.
// local object: the owner app of each removed field, the primary keys and the state of each record are under test.
// BC versions: 27, 28, 29 by CI

codeunit 51100 "REC TRS State More Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
    end;

    local procedure Cleanup()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        S.DeleteAll(false);
        T.DeleteAll(false);
        Commit();
    end;

    local procedure Fill(var S: Record "REC TRS Src")
    begin
        S."No." := 'C1';
        S.Name := 'Adam';
        S.Keep := 3;
    end;

    local procedure StoreSrc()
    var
        S: Record "REC TRS Src";
    begin
        Fill(S);
        S.Insert(false);
    end;

    local procedure StoreSecondSrc()
    var
        S: Record "REC TRS Src";
    begin
        S."No." := 'C2';
        S.Name := 'Eve';
        S.Keep := 4;
        S.Insert(false);
    end;

    local procedure StoreTgt(No: Code[20]; Live: Code[20])
    var
        T: Record "REC TRS Main Tgt";
    begin
        T."No." := No;
        T.Name := 'Stored';
        T.Keep := 7;
        T."TRS Prior No." := Live;
        T.Insert(false);
    end;

    local procedure Observe(KeyValue: Text; Name: Text; Keep: Integer; Live: Text)
    begin
        Observer.Observe('target', 'key=' + KeyValue + ' name=' + Name + ' keep=' + Format(Keep) + ' live=' + Live);
    end;

    local procedure Check(Expected: Text)
    begin
        Observer.Expect('target', Expected);
        Observer.Verify();
    end;

    // CLAIM: TransferFields into a target read by FindFirst raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Target_AfterFindFirst_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Initialize();
        StoreTgt('X1', 'KEEP');
        StoreTgt('X2', 'KEEP2');
        T.FindFirst();
        Fill(S);
        T.TransferFields(S);
        Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Check('key=C1 name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: TransferFields into a target read by FindLast raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Target_AfterFindLast_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Initialize();
        StoreTgt('X1', 'KEEP');
        StoreTgt('X2', 'KEEP2');
        T.FindLast();
        Fill(S);
        T.TransferFields(S);
        Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Check('key=C1 name=Adam keep=3 live=KEEP2');
    end;

    // CLAIM: TransferFields into a target read by FindSet raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Target_AfterFindSet_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Initialize();
        StoreTgt('X1', 'KEEP');
        StoreTgt('X2', 'KEEP2');
        T.FindSet();
        Fill(S);
        T.TransferFields(S);
        Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Check('key=C1 name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: TransferFields into a target moved by Next to the second row raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Target_AfterNext_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Initialize();
        StoreTgt('X1', 'KEEP');
        StoreTgt('X2', 'KEEP2');
        T.FindSet();
        T.Next();
        Fill(S);
        T.TransferFields(S);
        Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Check('key=C1 name=Adam keep=3 live=KEEP2');
    end;

    // CLAIM: TransferFields into a target after its own Modify raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Target_AfterModify_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Initialize();
        StoreTgt('X1', 'OLD');
        T.Get('X1');
        T."TRS Prior No." := 'KEEP';
        T.Modify(false);
        Fill(S);
        T.TransferFields(S);
        Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Check('key=C1 name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: TransferFields into a target after its own Delete raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Target_AfterDelete_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Initialize();
        StoreTgt('X1', 'KEEP');
        T.Get('X1');
        T.Delete(false);
        Fill(S);
        T.TransferFields(S);
        Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Check('key=C1 name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: TransferFields into a target after its own Rename raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Target_AfterRename_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Initialize();
        StoreTgt('X1', 'KEEP');
        T.Get('X1');
        T.Rename('X9');
        Fill(S);
        T.TransferFields(S);
        Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Check('key=C1 name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: TransferFields into a target read by Get with SetLoadFields that leaves the live field out, its key equal to the source's raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Target_PartiallyLoaded_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Initialize();
        StoreTgt('C1', 'KEEP');
        T.SetLoadFields(Name);
        T.Get('C1');
        Fill(S);
        T.TransferFields(S);
        Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Check('key=C1 name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: TransferFields into a target read by Get before a Commit raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Target_ReadBeforeCommit_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Initialize();
        StoreTgt('X1', 'KEEP');
        T.Get('X1');
        Commit();
        Fill(S);
        T.TransferFields(S);
        Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Cleanup();
        Check('key=C1 name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: TransferFields into a target read by Get before another variable writes its row raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Target_ReadBeforeOtherVariableModifies_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
        O: Record "REC TRS Main Tgt";
    begin
        Initialize();
        StoreTgt('X1', 'KEEP');
        T.Get('X1');
        O.Get('X1');
        O."TRS Prior No." := 'NEW';
        O.Modify(false);
        Fill(S);
        T.TransferFields(S);
        Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Check('key=C1 name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: TransferFields from a source read by GetBySystemId raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Source_AfterGetBySystemId_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
        O: Record "REC TRS Src";
    begin
        Initialize();
        StoreSrc();
        O.Get('C1');
        S.GetBySystemId(O.SystemId);
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Check('key=C1 name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: TransferFields from a source read by FindFirst with MarkedOnly raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Source_MarkedRead_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Initialize();
        StoreSrc();
        StoreSecondSrc();
        S.Get('C2');
        S.Mark(true);
        S.Get('C1');
        S.MarkedOnly(true);
        S.FindFirst();
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Check('key=C2 name=Eve keep=4 live=KEEP');
    end;

    // CLAIM: TransferFields from a source read by Get after LockTable raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Source_AfterLockTable_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Initialize();
        StoreSrc();
        S.LockTable();
        S.Get('C1');
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Check('key=C1 name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: TransferFields from a source read by Get with ReadIsolation UpdLock raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Source_ReadIsolationUpdLock_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Initialize();
        StoreSrc();
        S.ReadIsolation := IsolationLevel::UpdLock;
        S.Get('C1');
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Check('key=C1 name=Adam keep=3 live=KEEP');
    end;
}

// The cells with a second company, each in a codeunit of its own: creating a company creates all of its tables, which takes minutes on the
// Linux tier, and the test harness stops a codeunit after 10 minutes (see TestPermVerCompanyInsert.Codeunit.al). 51105 holds the shared steps.
codeunit 51102 "REC TRS Company Tgt Get Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "REC TRS Company Lib";

    // CLAIM: TransferFields into a target moved to another company by ChangeCompany and read there raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Target_ChangeCompany_AfterGet_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Lib.Initialize();
        Lib.NewCompany();
        T.ChangeCompany(Lib.OtherCompany());
        T."No." := 'X1';
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        T.Get('X1');
        Lib.Fill(S);
        T.TransferFields(S);
        Lib.Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Lib.DropCompany();
        Lib.Check('key=C1 name=Adam keep=3 live=KEEP');
    end;
}

codeunit 51103 "REC TRS Company Tgt Init Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "REC TRS Company Lib";

    // CLAIM: TransferFields into a target moved to another company by ChangeCompany and initialized raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Target_ChangeCompany_AfterInit_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Lib.Initialize();
        Lib.NewCompany();
        T.ChangeCompany(Lib.OtherCompany());
        T.Init();
        T."TRS Prior No." := 'KEEP';
        Lib.Fill(S);
        T.TransferFields(S);
        Lib.Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Lib.DropCompany();
        Lib.Check('key=C1 name=Adam keep=3 live=KEEP');
    end;
}

codeunit 51104 "REC TRS Company Src Get Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Lib: Codeunit "REC TRS Company Lib";

    // CLAIM: TransferFields from a source read by Get in another company after ChangeCompany raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure Source_ChangeCompany_AfterGet_LiveFieldKept()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Lib.Initialize();
        Lib.NewCompany();
        S.ChangeCompany(Lib.OtherCompany());
        Lib.Fill(S);
        S.Insert(false);
        S.Get('C1');
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Lib.Observe(T."No.", T.Name, T.Keep, T."TRS Prior No.");
        Lib.DropCompany();
        Lib.Check('key=C1 name=Adam keep=3 live=KEEP');
    end;
}

codeunit 51105 "REC TRS Company Lib"
{
    var
        Observer: Codeunit "Probe Observer";

    procedure Initialize()
    var
        S: Record "REC TRS Src";
        T: Record "REC TRS Main Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
    end;

    procedure Fill(var S: Record "REC TRS Src")
    begin
        S."No." := 'C1';
        S.Name := 'Adam';
        S.Keep := 3;
    end;

    procedure OtherCompany(): Text[30]
    begin
        exit('REC TRS OTHER');
    end;

    // ChangeCompany needs a second company: inserted and committed, and deleted with its rows at the end of the test.
    procedure NewCompany()
    var
        Company: Record Company;
    begin
        DropCompany();
        Company.Init();
        Company.Name := OtherCompany();
        Company.Insert();
        Commit();
    end;

    procedure DropCompany()
    var
        Company: Record Company;
    begin
        if Company.Get(OtherCompany()) then
            Company.Delete(true);
        Commit();
    end;

    procedure Observe(KeyValue: Text; Name: Text; Keep: Integer; Live: Text)
    begin
        Observer.Observe('target', 'key=' + KeyValue + ' name=' + Name + ' keep=' + Format(Keep) + ' live=' + Live);
    end;

    procedure Check(Expected: Text)
    begin
        Observer.Expect('target', Expected);
        Observer.Verify();
    end;
}

codeunit 51101 "REC TRS Key Shape Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Observe(KeyValue: Text; Name: Text; Keep: Integer; Live: Text)
    begin
        Observer.Observe('target', 'key=' + KeyValue + ' name=' + Name + ' keep=' + Format(Keep) + ' live=' + Live);
    end;

    local procedure Check(Expected: Text)
    begin
        Observer.Expect('target', Expected);
        Observer.Verify();
    end;

    // CLAIM: with a primary key of the source (Code[10]), of the target (Code[10]), TransferFields from a source read by Get into an initialized target raises nothing, copies the key, Name and
    // Keep, and the live target field keeps its value.
    [Test]
    procedure KeyCode10_SourceAfterGet_TargetAfterInit_LiveFieldKept()
    var
        S: Record "REC TRS K Code10 Src";
        T: Record "REC TRS K Code10 Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
        S."No." := 'K1';
        S.Name := 'Adam';
        S.Keep := 3;
        S.Insert(false);
        Clear(S);
        S.Get('K1');
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Code[10]), of the target (Code[10]), TransferFields into a target read by Get, whose stored row has another key, raises nothing, takes the
    // source's key, Name and Keep, and the live target field keeps the stored value.
    [Test]
    procedure KeyCode10_SourceBuilt_TargetAfterGet_LiveFieldKept()
    var
        S: Record "REC TRS K Code10 Src";
        T: Record "REC TRS K Code10 Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."No." := 'K2';
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.Get('K2');
        S."No." := 'K1';
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Code[50]), of the target (Code[50]), TransferFields from a source read by Get into an initialized target raises nothing, copies the key, Name and
    // Keep, and the live target field keeps its value.
    [Test]
    procedure KeyCode50_SourceAfterGet_TargetAfterInit_LiveFieldKept()
    var
        S: Record "REC TRS K Code50 Src";
        T: Record "REC TRS K Code50 Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
        S."No." := 'K1';
        S.Name := 'Adam';
        S.Keep := 3;
        S.Insert(false);
        Clear(S);
        S.Get('K1');
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Code[50]), of the target (Code[50]), TransferFields into a target read by Get, whose stored row has another key, raises nothing, takes the
    // source's key, Name and Keep, and the live target field keeps the stored value.
    [Test]
    procedure KeyCode50_SourceBuilt_TargetAfterGet_LiveFieldKept()
    var
        S: Record "REC TRS K Code50 Src";
        T: Record "REC TRS K Code50 Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."No." := 'K2';
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.Get('K2');
        S."No." := 'K1';
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Code[10]), of the target (Code[20]), TransferFields from a source read by Get into an initialized target raises nothing, copies the key, Name and
    // Keep, and the live target field keeps its value.
    [Test]
    procedure KeyCode10IntoCode20_SourceAfterGet_TargetAfterInit_LiveFieldKept()
    var
        S: Record "REC TRS K C10C20 Src";
        T: Record "REC TRS K C10C20 Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
        S."No." := 'K1';
        S.Name := 'Adam';
        S.Keep := 3;
        S.Insert(false);
        Clear(S);
        S.Get('K1');
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Code[10]), of the target (Code[20]), TransferFields into a target read by Get, whose stored row has another key, raises nothing, takes the
    // source's key, Name and Keep, and the live target field keeps the stored value.
    [Test]
    procedure KeyCode10IntoCode20_SourceBuilt_TargetAfterGet_LiveFieldKept()
    var
        S: Record "REC TRS K C10C20 Src";
        T: Record "REC TRS K C10C20 Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."No." := 'K2';
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.Get('K2');
        S."No." := 'K1';
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Text[30]), of the target (Text[30]), TransferFields from a source read by Get into an initialized target raises nothing, copies the key, Name and
    // Keep, and the live target field keeps its value.
    [Test]
    procedure KeyText30_SourceAfterGet_TargetAfterInit_LiveFieldKept()
    var
        S: Record "REC TRS K Text Src";
        T: Record "REC TRS K Text Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
        S."No." := 'Key one';
        S.Name := 'Adam';
        S.Keep := 3;
        S.Insert(false);
        Clear(S);
        S.Get('Key one');
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(Format((T."No." = 'Key one')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Text[30]), of the target (Text[30]), TransferFields into a target read by Get, whose stored row has another key, raises nothing, takes the
    // source's key, Name and Keep, and the live target field keeps the stored value.
    [Test]
    procedure KeyText30_SourceBuilt_TargetAfterGet_LiveFieldKept()
    var
        S: Record "REC TRS K Text Src";
        T: Record "REC TRS K Text Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."No." := 'Key two';
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.Get('Key two');
        S."No." := 'Key one';
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."No." = 'Key one')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Guid), of the target (Guid), TransferFields from a source read by Get into an initialized target raises nothing, copies the key, Name and
    // Keep, and the live target field keeps its value.
    [Test]
    procedure KeyGuid_SourceAfterGet_TargetAfterInit_LiveFieldKept()
    var
        S: Record "REC TRS K Guid Src";
        T: Record "REC TRS K Guid Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
        S.Id := '{11111111-2222-3333-4444-555555555555}';
        S.Name := 'Adam';
        S.Keep := 3;
        S.Insert(false);
        Clear(S);
        S.Get('{11111111-2222-3333-4444-555555555555}');
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(Format((T.Id = '{11111111-2222-3333-4444-555555555555}')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Guid), of the target (Guid), TransferFields into a target read by Get, whose stored row has another key, raises nothing, takes the
    // source's key, Name and Keep, and the live target field keeps the stored value.
    [Test]
    procedure KeyGuid_SourceBuilt_TargetAfterGet_LiveFieldKept()
    var
        S: Record "REC TRS K Guid Src";
        T: Record "REC TRS K Guid Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T.Id := '{66666666-7777-8888-9999-000000000000}';
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.Get('{66666666-7777-8888-9999-000000000000}');
        S.Id := '{11111111-2222-3333-4444-555555555555}';
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T.Id = '{11111111-2222-3333-4444-555555555555}')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Option), of the target (Option), TransferFields from a source read by Get into an initialized target raises nothing, copies the key, Name and
    // Keep, and the live target field keeps its value.
    [Test]
    procedure KeyOption_SourceAfterGet_TargetAfterInit_LiveFieldKept()
    var
        S: Record "REC TRS K Option Src";
        T: Record "REC TRS K Option Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
        S.Kind := 1;
        S.Name := 'Adam';
        S.Keep := 3;
        S.Insert(false);
        Clear(S);
        S.Get(1);
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(Format((T.Kind = 1)), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Option), of the target (Option), TransferFields into a target read by Get, whose stored row has another key, raises nothing, takes the
    // source's key, Name and Keep, and the live target field keeps the stored value.
    [Test]
    procedure KeyOption_SourceBuilt_TargetAfterGet_LiveFieldKept()
    var
        S: Record "REC TRS K Option Src";
        T: Record "REC TRS K Option Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T.Kind := 2;
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.Get(2);
        S.Kind := 1;
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T.Kind = 1)), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Date), of the target (Date), TransferFields from a source read by Get into an initialized target raises nothing, copies the key, Name and
    // Keep, and the live target field keeps its value.
    [Test]
    procedure KeyDate_SourceAfterGet_TargetAfterInit_LiveFieldKept()
    var
        S: Record "REC TRS K Date Src";
        T: Record "REC TRS K Date Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
        S."Posting Date" := 20260131D;
        S.Name := 'Adam';
        S.Keep := 3;
        S.Insert(false);
        Clear(S);
        S.Get(20260131D);
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(Format((T."Posting Date" = 20260131D)), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Date), of the target (Date), TransferFields into a target read by Get, whose stored row has another key, raises nothing, takes the
    // source's key, Name and Keep, and the live target field keeps the stored value.
    [Test]
    procedure KeyDate_SourceBuilt_TargetAfterGet_LiveFieldKept()
    var
        S: Record "REC TRS K Date Src";
        T: Record "REC TRS K Date Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."Posting Date" := 20261231D;
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.Get(20261231D);
        S."Posting Date" := 20260131D;
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."Posting Date" = 20260131D)), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Code[20], Integer), of the target (Code[20], Integer), TransferFields from a source read by Get into an initialized target raises nothing, copies the key, Name and
    // Keep, and the live target field keeps its value.
    [Test]
    procedure KeyTwoFields_SourceAfterGet_TargetAfterInit_LiveFieldKept()
    var
        S: Record "REC TRS K Two Src";
        T: Record "REC TRS K Two Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
        S."No." := 'K1';
        S."Line No." := 10000;
        S.Name := 'Adam';
        S.Keep := 3;
        S.Insert(false);
        Clear(S);
        S.Get('K1', 10000);
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1') and (T."Line No." = 10000)), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Code[20], Integer), of the target (Code[20], Integer), TransferFields into a target read by Get, whose stored row has another key, raises nothing, takes the
    // source's key, Name and Keep, and the live target field keeps the stored value.
    [Test]
    procedure KeyTwoFields_SourceBuilt_TargetAfterGet_LiveFieldKept()
    var
        S: Record "REC TRS K Two Src";
        T: Record "REC TRS K Two Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."No." := 'K2';
        T."Line No." := 20000;
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.Get('K2', 20000);
        S."No." := 'K1';
        S."Line No." := 10000;
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1') and (T."Line No." = 10000)), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Code[10], Integer, Date), of the target (Code[10], Integer, Date), TransferFields from a source read by Get into an initialized target raises nothing, copies the key, Name and
    // Keep, and the live target field keeps its value.
    [Test]
    procedure KeyThreeFields_SourceAfterGet_TargetAfterInit_LiveFieldKept()
    var
        S: Record "REC TRS K Three Src";
        T: Record "REC TRS K Three Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
        S."No." := 'K1';
        S."Line No." := 10000;
        S."Posting Date" := 20260131D;
        S.Name := 'Adam';
        S.Keep := 3;
        S.Insert(false);
        Clear(S);
        S.Get('K1', 10000, 20260131D);
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1') and (T."Line No." = 10000) and (T."Posting Date" = 20260131D)), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source (Code[10], Integer, Date), of the target (Code[10], Integer, Date), TransferFields into a target read by Get, whose stored row has another key, raises nothing, takes the
    // source's key, Name and Keep, and the live target field keeps the stored value.
    [Test]
    procedure KeyThreeFields_SourceBuilt_TargetAfterGet_LiveFieldKept()
    var
        S: Record "REC TRS K Three Src";
        T: Record "REC TRS K Three Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."No." := 'K2';
        T."Line No." := 20000;
        T."Posting Date" := 20261231D;
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.Get('K2', 20000, 20261231D);
        S."No." := 'K1';
        S."Line No." := 10000;
        S."Posting Date" := 20260131D;
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1') and (T."Line No." = 10000) and (T."Posting Date" = 20260131D)), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source and the target of Code[50], Text[30], Guid, Option, TransferFields from a source read by Get into an initialized target raises nothing, copies the key, Name and
    // Keep, and the live target field keeps its value.
    [Test]
    procedure KeyFourFields_SourceAfterGet_TargetAfterInit_LiveFieldKept()
    var
        S: Record "REC TRS K Four Src";
        T: Record "REC TRS K Four Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
        S."No." := 'K1';
        S."Name Part" := 'Part one';
        S."Ref Id" := '{11111111-2222-3333-4444-555555555555}';
        S.Kind := 1;
        S.Name := 'Adam';
        S.Keep := 3;
        S.Insert(false);
        Clear(S);
        S.Get('K1', 'Part one', '{11111111-2222-3333-4444-555555555555}', 1);
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1') and (T."Name Part" = 'Part one') and (T."Ref Id" = '{11111111-2222-3333-4444-555555555555}') and (T.Kind = 1)), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source and the target of Code[50], Text[30], Guid, Option, TransferFields into a target read by Get, whose stored row has another key, raises nothing, takes the
    // source's key, Name and Keep, and the live target field keeps the stored value.
    [Test]
    procedure KeyFourFields_SourceBuilt_TargetAfterGet_LiveFieldKept()
    var
        S: Record "REC TRS K Four Src";
        T: Record "REC TRS K Four Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."No." := 'K2';
        T."Name Part" := 'Part two';
        T."Ref Id" := '{66666666-7777-8888-9999-000000000000}';
        T.Kind := 2;
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.Get('K2', 'Part two', '{66666666-7777-8888-9999-000000000000}', 2);
        S."No." := 'K1';
        S."Name Part" := 'Part one';
        S."Ref Id" := '{11111111-2222-3333-4444-555555555555}';
        S.Kind := 1;
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1') and (T."Name Part" = 'Part one') and (T."Ref Id" = '{11111111-2222-3333-4444-555555555555}') and (T.Kind = 1)), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source and the target of Code[50], Text[30], Guid, Option, TransferFields into a target read by Get with SetLoadFields that leaves the live field out, its key equal to the
    // source's, raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure KeyFourFields_TargetPartiallyLoaded_LiveFieldKept()
    var
        S: Record "REC TRS K Four Src";
        T: Record "REC TRS K Four Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."No." := 'K1';
        T."Name Part" := 'Part one';
        T."Ref Id" := '{11111111-2222-3333-4444-555555555555}';
        T.Kind := 1;
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.SetLoadFields(Name);
        T.Get('K1', 'Part one', '{11111111-2222-3333-4444-555555555555}', 1);
        S."No." := 'K1';
        S."Name Part" := 'Part one';
        S."Ref Id" := '{11111111-2222-3333-4444-555555555555}';
        S.Kind := 1;
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1') and (T."Name Part" = 'Part one') and (T."Ref Id" = '{11111111-2222-3333-4444-555555555555}') and (T.Kind = 1)), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source and the target of Date, Integer, Code[10], Code[20], Code[10] into Code[20], Guid, TransferFields from a source read by Get into an initialized target raises nothing, copies the key, Name and
    // Keep, and the live target field keeps its value.
    [Test]
    procedure KeySixFields_SourceAfterGet_TargetAfterInit_LiveFieldKept()
    var
        S: Record "REC TRS K Six Src";
        T: Record "REC TRS K Six Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
        S."Posting Date" := 20260131D;
        S."Line No." := 10000;
        S."Short Code" := 'S1';
        S."No." := 'K1';
        S."Wide Code" := 'W1';
        S."Ref Id" := '{11111111-2222-3333-4444-555555555555}';
        S.Name := 'Adam';
        S.Keep := 3;
        S.Insert(false);
        Clear(S);
        S.Get(20260131D, 10000, 'S1', 'K1', 'W1', '{11111111-2222-3333-4444-555555555555}');
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(Format((T."Posting Date" = 20260131D) and (T."Line No." = 10000) and (T."Short Code" = 'S1') and (T."No." = 'K1') and (T."Wide Code" = 'W1') and (T."Ref Id" = '{11111111-2222-3333-4444-555555555555}')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source and the target of Date, Integer, Code[10], Code[20], Code[10] into Code[20], Guid, TransferFields into a target read by Get, whose stored row has another key, raises nothing, takes the
    // source's key, Name and Keep, and the live target field keeps the stored value.
    [Test]
    procedure KeySixFields_SourceBuilt_TargetAfterGet_LiveFieldKept()
    var
        S: Record "REC TRS K Six Src";
        T: Record "REC TRS K Six Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."Posting Date" := 20261231D;
        T."Line No." := 20000;
        T."Short Code" := 'S2';
        T."No." := 'K2';
        T."Wide Code" := 'W2';
        T."Ref Id" := '{66666666-7777-8888-9999-000000000000}';
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.Get(20261231D, 20000, 'S2', 'K2', 'W2', '{66666666-7777-8888-9999-000000000000}');
        S."Posting Date" := 20260131D;
        S."Line No." := 10000;
        S."Short Code" := 'S1';
        S."No." := 'K1';
        S."Wide Code" := 'W1';
        S."Ref Id" := '{11111111-2222-3333-4444-555555555555}';
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."Posting Date" = 20260131D) and (T."Line No." = 10000) and (T."Short Code" = 'S1') and (T."No." = 'K1') and (T."Wide Code" = 'W1') and (T."Ref Id" = '{11111111-2222-3333-4444-555555555555}')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source and the target of Date, Integer, Code[10], Code[20], Code[10] into Code[20], Guid, TransferFields into a target read by Get with SetLoadFields that leaves the live field out, its key equal to the
    // source's, raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure KeySixFields_TargetPartiallyLoaded_LiveFieldKept()
    var
        S: Record "REC TRS K Six Src";
        T: Record "REC TRS K Six Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."Posting Date" := 20260131D;
        T."Line No." := 10000;
        T."Short Code" := 'S1';
        T."No." := 'K1';
        T."Wide Code" := 'W1';
        T."Ref Id" := '{11111111-2222-3333-4444-555555555555}';
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.SetLoadFields(Name);
        T.Get(20260131D, 10000, 'S1', 'K1', 'W1', '{11111111-2222-3333-4444-555555555555}');
        S."Posting Date" := 20260131D;
        S."Line No." := 10000;
        S."Short Code" := 'S1';
        S."No." := 'K1';
        S."Wide Code" := 'W1';
        S."Ref Id" := '{11111111-2222-3333-4444-555555555555}';
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."Posting Date" = 20260131D) and (T."Line No." = 10000) and (T."Short Code" = 'S1') and (T."No." = 'K1') and (T."Wide Code" = 'W1') and (T."Ref Id" = '{11111111-2222-3333-4444-555555555555}')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source and the target of Integer, Code[20], TransferFields from a source read by Get into an initialized target raises nothing, copies the key, Name and
    // Keep, and the live target field keeps its value.
    [Test]
    procedure KeyIntegerCode20_SourceAfterGet_TargetAfterInit_LiveFieldKept()
    var
        S: Record "REC TRS K Rev Src";
        T: Record "REC TRS K Rev Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
        S."Line No." := 10000;
        S."No." := 'K1';
        S.Name := 'Adam';
        S.Keep := 3;
        S.Insert(false);
        Clear(S);
        S.Get(10000, 'K1');
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(Format((T."Line No." = 10000) and (T."No." = 'K1')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source and the target of Integer, Code[20], TransferFields into a target read by Get, whose stored row has another key, raises nothing, takes the
    // source's key, Name and Keep, and the live target field keeps the stored value.
    [Test]
    procedure KeyIntegerCode20_SourceBuilt_TargetAfterGet_LiveFieldKept()
    var
        S: Record "REC TRS K Rev Src";
        T: Record "REC TRS K Rev Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."Line No." := 20000;
        T."No." := 'K2';
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.Get(20000, 'K2');
        S."Line No." := 10000;
        S."No." := 'K1';
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."Line No." = 10000) and (T."No." = 'K1')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source and the target of Integer, Code[20], TransferFields into a target read by Get with SetLoadFields that leaves the live field out, its key equal to the
    // source's, raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure KeyIntegerCode20_TargetPartiallyLoaded_LiveFieldKept()
    var
        S: Record "REC TRS K Rev Src";
        T: Record "REC TRS K Rev Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."Line No." := 10000;
        T."No." := 'K1';
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.SetLoadFields(Name);
        T.Get(10000, 'K1');
        S."Line No." := 10000;
        S."No." := 'K1';
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."Line No." = 10000) and (T."No." = 'K1')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source and the target of Code[20], Code[20], TransferFields from a source read by Get into an initialized target raises nothing, copies the key, Name and
    // Keep, and the live target field keeps its value.
    [Test]
    procedure KeyTwoCode20_SourceAfterGet_TargetAfterInit_LiveFieldKept()
    var
        S: Record "REC TRS K Pair Src";
        T: Record "REC TRS K Pair Tgt";
    begin
        Observer.Discard();
        S.DeleteAll(false);
        T.DeleteAll(false);
        S."No." := 'K1';
        S."Ref No." := 'R1';
        S.Name := 'Adam';
        S.Keep := 3;
        S.Insert(false);
        Clear(S);
        S.Get('K1', 'R1');
        T.Init();
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1') and (T."Ref No." = 'R1')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source and the target of Code[20], Code[20], TransferFields into a target read by Get, whose stored row has another key, raises nothing, takes the
    // source's key, Name and Keep, and the live target field keeps the stored value.
    [Test]
    procedure KeyTwoCode20_SourceBuilt_TargetAfterGet_LiveFieldKept()
    var
        S: Record "REC TRS K Pair Src";
        T: Record "REC TRS K Pair Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."No." := 'K2';
        T."Ref No." := 'R2';
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.Get('K2', 'R2');
        S."No." := 'K1';
        S."Ref No." := 'R1';
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1') and (T."Ref No." = 'R1')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;

    // CLAIM: with a primary key of the source and the target of Code[20], Code[20], TransferFields into a target read by Get with SetLoadFields that leaves the live field out, its key equal to the
    // source's, raises nothing, copies the key, Name and Keep, and the live target field keeps its value.
    [Test]
    procedure KeyTwoCode20_TargetPartiallyLoaded_LiveFieldKept()
    var
        S: Record "REC TRS K Pair Src";
        T: Record "REC TRS K Pair Tgt";
    begin
        Observer.Discard();
        T.DeleteAll(false);
        T."No." := 'K1';
        T."Ref No." := 'R1';
        T.Name := 'Before';
        T.Keep := 7;
        T."TRS Prior No." := 'KEEP';
        T.Insert(false);
        Clear(T);
        T.SetLoadFields(Name);
        T.Get('K1', 'R1');
        S."No." := 'K1';
        S."Ref No." := 'R1';
        S.Name := 'Adam';
        S.Keep := 3;
        T.TransferFields(S);
        Observe(Format((T."No." = 'K1') and (T."Ref No." = 'R1')), T.Name, T.Keep, T."TRS Prior No.");
        Check('key=Yes name=Adam keep=3 live=KEEP');
    end;
}
