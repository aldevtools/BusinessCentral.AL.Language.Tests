// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert--method
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extension-install-code
// Scope: in-scope
// Fixtures used: LT ISC Row, Ref, Trig, Src, Dst, Cells, Insert And End, Subs (IsInstallClock.al); LT ISC Order, Names
// (IsInstallOrderNames.al); LT Y79 XA Order and the install codeunit 61376 of XApp A (the InstallOrder_ tests).
// The InstallOrder_ tests were measured locally on BC 28.5 only; 27 and 29 are measured by the CI run.
// Probe: al-runner pull request 11291. When BC sets SystemCreatedAt: at the call that adds the row, in install code and in a test
//   session, also for a plain Insert() whose result is not used. Measured with a standalone app on BC 27.5, 28.5 and 29.0 (local
//   observe), 2026-12-23. A plain Insert() is often not yet sent to SQL when the call returns, and still carries the time of
//   the call. Only relations are asserted: gaps between rows, from Sleep(1500) between them.
// BC versions: 27 - 29
codeunit 79273 "LT ISC Install Clock Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure AssertGap(RowCode: Code[50]; RefCode: Code[50]; MinMs: Integer)
    var
        Row: Record "LT ISC Row";
        Ref: Record "LT ISC Ref";
        Gap: Duration;
    begin
        Row.Get(RowCode);
        Ref.Get(RefCode);
        Gap := Ref.SystemCreatedAt - Row.SystemCreatedAt;
        Assert.IsTrue(Gap >= MinMs, StrSubstNo('%1: the reference row is %2 newer, expected at least %3 ms', RowCode, Gap, MinMs));
    end;

    local procedure AssertOlder(Older: Code[50]; Newer: Code[50])
    var
        First: Record "LT ISC Row";
        Second: Record "LT ISC Row";
    begin
        First.Get(Older);
        Second.Get(Newer);
        Assert.IsTrue(Second.SystemCreatedAt - First.SystemCreatedAt >= 1000, StrSubstNo('%1 and %2 are less than 1000 ms apart', Older, Newer));
    end;

    local procedure Clean(Cell: Code[50])
    var
        Row: Record "LT ISC Row";
        Ref: Record "LT ISC Ref";
        Trig: Record "LT ISC Trig";
        Src: Record "LT ISC Src";
    begin
        Row.SetFilter("Code", '%1*', Cell);
        Row.DeleteAll();
        Ref.SetFilter("Code", '%1*', Cell);
        Ref.DeleteAll();
        Trig.SetFilter("Code", '%1*', Cell);
        Trig.DeleteAll();
        Src.SetFilter("Code", '%1*', Cell);
        Src.DeleteAll();
    end;

    [Test]
    procedure Install_PlainInsert_StampedAtTheCall()
    begin
        AssertGap('I-PLAININSERT', 'I-PLAININSERT', 1000);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_PlainInsert_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-PLAININSERT');
        Cells.PlainInsert('T-');
        AssertGap('T-PLAININSERT', 'T-PLAININSERT', 1000);
    end;

    [Test]
    procedure Install_InsertFalse_StampedAtTheCall()
    begin
        AssertGap('I-INSERTFALSE', 'I-INSERTFALSE', 1000);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_InsertFalse_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-INSERTFALSE');
        Cells.InsertFalse('T-');
        AssertGap('T-INSERTFALSE', 'T-INSERTFALSE', 1000);
    end;

    [Test]
    procedure Install_InsertTrue_StampedAtTheCall()
    begin
        AssertGap('I-INSERTTRUE', 'I-INSERTTRUE', 1000);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_InsertTrue_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-INSERTTRUE');
        Cells.InsertTrue('T-');
        AssertGap('T-INSERTTRUE', 'T-INSERTTRUE', 1000);
    end;

    [Test]
    procedure Install_InsertWithSystemId_StampedAtTheCall()
    begin
        AssertGap('I-INSERTWITHSYSTEMID', 'I-INSERTWITHSYSTEMID', 1000);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_InsertWithSystemId_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-INSERTWITHSYSTEMID');
        Cells.InsertWithSystemId('T-');
        AssertGap('T-INSERTWITHSYSTEMID', 'T-INSERTWITHSYSTEMID', 1000);
    end;

    [Test]
    procedure Install_InsertInIf_StampedAtTheCall()
    begin
        AssertGap('I-INSERTINIF', 'I-INSERTINIF', 1000);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_InsertInIf_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-INSERTINIF');
        Cells.InsertInIf('T-');
        AssertGap('T-INSERTINIF', 'T-INSERTINIF', 1000);
    end;

    [Test]
    procedure Install_InsertAssigned_StampedAtTheCall()
    begin
        AssertGap('I-INSERTASSIGNED', 'I-INSERTASSIGNED', 1000);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_InsertAssigned_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-INSERTASSIGNED');
        Cells.InsertAssigned('T-');
        AssertGap('T-INSERTASSIGNED', 'T-INSERTASSIGNED', 1000);
    end;

    [Test]
    procedure Install_RecordRefInsert_StampedAtTheCall()
    begin
        AssertGap('I-RECORDREFINSERT', 'I-RECORDREFINSERT', 1000);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_RecordRefInsert_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-RECORDREFINSERT');
        Cells.RecordRefInsert('T-');
        AssertGap('T-RECORDREFINSERT', 'T-RECORDREFINSERT', 1000);
    end;

    [Test]
    procedure Install_RecordRefInsertInIf_StampedAtTheCall()
    begin
        AssertGap('I-RECORDREFINSERTINIF', 'I-RECORDREFINSERTINIF', 1000);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_RecordRefInsertInIf_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-RECORDREFINSERTINIF');
        Cells.RecordRefInsertInIf('T-');
        AssertGap('T-RECORDREFINSERTINIF', 'T-RECORDREFINSERTINIF', 1000);
    end;

    [Test]
    procedure Install_ThenModify_StampedAtTheCall()
    begin
        AssertGap('I-THENMODIFY', 'I-THENMODIFY', 2500);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_ThenModify_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-THENMODIFY');
        Cells.ThenModify('T-');
        AssertGap('T-THENMODIFY', 'T-THENMODIFY', 2500);
    end;

    [Test]
    procedure Install_CodeunitEnds_StampedAtTheCall()
    begin
        AssertGap('I-CODEUNITENDS', 'I-CODEUNITENDS', 2500);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_CodeunitEnds_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-CODEUNITENDS');
        Cells.CodeunitEnds('T-');
        AssertGap('T-CODEUNITENDS', 'T-CODEUNITENDS', 2500);
    end;

    [Test]
    procedure Install_ThenCommit_StampedAtTheCall()
    begin
        AssertGap('I-THENCOMMIT', 'I-THENCOMMIT', 2500);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_ThenCommit_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-THENCOMMIT');
        Cells.ThenCommit('T-');
        AssertGap('T-THENCOMMIT', 'T-THENCOMMIT', 2500);
    end;

    [Test]
    procedure Install_ThenGet_StampedAtTheCall()
    begin
        AssertGap('I-THENGET', 'I-THENGET', 2500);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_ThenGet_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-THENGET');
        Cells.ThenGet('T-');
        AssertGap('T-THENGET', 'T-THENGET', 2500);
    end;

    [Test]
    procedure Install_ThenFindSet_StampedAtTheCall()
    begin
        AssertGap('I-THENFINDSET', 'I-THENFINDSET', 2500);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_ThenFindSet_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-THENFINDSET');
        Cells.ThenFindSet('T-');
        AssertGap('T-THENFINDSET', 'T-THENFINDSET', 2500);
    end;

    [Test]
    procedure Install_ThenOtherTableWrite_StampedAtTheCall()
    begin
        AssertGap('I-THENOTHERTABLEWRITE', 'I-THENOTHERTABLEWRITE', 2500);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_ThenOtherTableWrite_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-THENOTHERTABLEWRITE');
        Cells.ThenOtherTableWrite('T-');
        AssertGap('T-THENOTHERTABLEWRITE', 'T-THENOTHERTABLEWRITE', 2500);
    end;

    [Test]
    procedure Install_SubscriberPlainTrigger_StampedAtTheCall()
    begin
        AssertGap('I-SUBSCRIBERPLAINTRIGGER', 'I-SUBSCRIBERPLAINTRIGGER', 1000);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_SubscriberPlainTrigger_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-SUBSCRIBERPLAINTRIGGER');
        Cells.SubscriberPlainTrigger('T-');
        AssertGap('T-SUBSCRIBERPLAINTRIGGER', 'T-SUBSCRIBERPLAINTRIGGER', 1000);
    end;

    [Test]
    procedure Install_SubscriberUsedTrigger_StampedAtTheCall()
    begin
        AssertGap('I-SUBSCRIBERUSEDTRIGGER', 'I-SUBSCRIBERUSEDTRIGGER', 1000);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_SubscriberUsedTrigger_StampedAtTheCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-SUBSCRIBERUSEDTRIGGER');
        Cells.SubscriberUsedTrigger('T-');
        AssertGap('T-SUBSCRIBERUSEDTRIGGER', 'T-SUBSCRIBERUSEDTRIGGER', 1000);
    end;

    [Test]
    procedure Install_Loop_EachRowStampedAtItsCall()
    begin
        AssertOlder('I-LOOP1', 'I-LOOP2');
        AssertOlder('I-LOOP2', 'I-LOOP3');
        AssertGap('I-LOOP3', 'I-LOOP', 1000);
    end;

    [Test]
    [TransactionModel(TransactionModel::AutoCommit)]
    procedure Session_Loop_EachRowStampedAtItsCall()
    var
        Cells: Codeunit "LT ISC Cells";
    begin
        Clean('T-LOOP');
        Cells.Loop('T-');
        AssertOlder('T-LOOP1', 'T-LOOP2');
        AssertOlder('T-LOOP2', 'T-LOOP3');
        AssertGap('T-LOOP3', 'T-LOOP', 1000);
    end;

    [Test]
    procedure Install_CopyRows_StampedAtTheCall()
    var
        Src: Record "LT ISC Src";
        Dst: Record "LT ISC Dst";
        Ref: Record "LT ISC Ref";
    begin
        Src.Get('I-COPYROWS');
        Dst.Get('I-COPYROWS');
        Ref.Get('I-COPYROWS');
        Assert.IsTrue(Dst.SystemCreatedAt - Src.SystemCreatedAt >= 1000, 'the copy is not newer than its source row');
        Assert.IsTrue(Ref.SystemCreatedAt - Dst.SystemCreatedAt >= 1000, 'the copy was not stamped at CopyRows');
    end;

    [Test]
    procedure Install_TwoInstallParts_StampedAtTheCall()
    begin
        AssertGap('I-TWOPARTS', 'I-TWOPARTS', 2500);
    end;

    [Test]
    procedure InstallSession_CompanyOpenCompleted_PlainInsertStampedAtTheCall()
    var
        Row: Record "LT ISC Row";
    begin
        Row.SetFilter("Code", 'OPEN-*');
        Assert.IsTrue(Row.FindSet(), 'no row from the subscriber in the install session');
        repeat
            AssertGap(Row.Code, Row.Code, 1000);
        until Row.Next() = 0;
    end;

    [Test]
    procedure InstallSession_AfterLogin_PlainInsertStampedAtTheCall()
    var
        Row: Record "LT ISC Row";
    begin
        Row.SetFilter("Code", 'LOGIN-*');
        Assert.IsTrue(Row.FindSet(), 'no row from the subscriber in the install session');
        repeat
            AssertGap(Row.Code, Row.Code, 1000);
        until Row.Next() = 0;
    end;

    [Test]
    procedure InstallOrder_OneCodeunit_SubscribersByCharacterCodesOfNames()
    var
        Log: Record "LT ISC Order";
        Tags: Text;
    begin
        // [SCENARIO] The install subscribers of one codeunit run in the order of the character codes of their names.
        Log.SetRange(Company, CompanyName());
        if Log.FindSet() then
            repeat
                Tags += Log.Tag + ';';
            until Log.Next() = 0;
        Assert.AreEqual('B2;Z;_x;a b;a-b;a10;a9;aB2;ab;b1;Ä;', Tags, 'order of the install subscribers');
    end;

    [Test]
    procedure InstallOrder_OneCodeunit_PerCompanyTriggerHasThePlaceOfItsName()
    begin
        // [SCENARIO] OnInstallAppPerCompany runs between the subscribers of its codeunit whose names sort before and after its own.
        Assert.AreEqual('Aaron;OnInstallAppPerCompanx;trigger;OnInstallAppPerCompanz;Zebra;onAlower;', XaOrder(CompanyName(), 'both'), 'per company');
    end;

    [Test]
    procedure InstallOrder_OneCodeunit_PerDatabaseTriggerHasThePlaceOfItsName()
    begin
        // [SCENARIO] OnInstallAppPerDatabase runs between the subscribers of its codeunit whose names sort before and after its own.
        Assert.AreEqual('OnInstallAppPerDatabasd;trigger;OnInstallAppPerDatabasf;ona;', XaOrder('', 'bothdb'), 'per database');
    end;

    local procedure XaOrder(Company: Text; Part: Text) Tags: Text
    var
        Log: Record "LT Y79 XA Order";
    begin
        Log.SetRange(Company, Company);
        Log.SetRange(Part, Part);
        if Log.FindSet() then
            repeat
                Tags += Log.Tag + ';';
            until Log.Next() = 0;
    end;
}
