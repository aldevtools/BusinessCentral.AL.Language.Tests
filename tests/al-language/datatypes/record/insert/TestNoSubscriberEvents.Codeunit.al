// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Fixtures used: ALT No Subscriber Table (60590), ALT Subscribed Table (60593),
//                ALT Subscribed Table Sub (60591), ALT Trigger Log (60003)
//
// What these pin: the platform decides per (table, event) whether an event has any
// subscriber, and an event with NONE fires nothing. Every arm is written as a PAIR against
// the same write sequence, because a single table cannot tell "subscribers fired" apart
// from "every table fires unconditionally" -- both produce a log entry for the subscribed
// table, and only the negative arm separates them.
//
// The distinction is observable in AL only through the subscriber's side effect, so the
// negative arm asserts a count of zero on a table nothing subscribes to. Adding an
// [EventSubscriber] for "ALT No Subscriber Table" anywhere in this app inverts that arm's
// meaning silently -- the fixture file says so too.
codeunit 60592 "Test No Subscriber Events"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    // -- Arm 1: a table with no subscriber logs nothing on Insert ----------------------

    [Test]
    procedure Record_Insert_TableWithNoEventSubscriber_FiresNothing()
    var
        NoSub: Record "ALT No Subscriber Table";
        TrigLog: Record "ALT Trigger Log";
    begin
        Initialize();

        NoSub.Init();
        NoSub."Entry No." := 1;
        NoSub.Value := 11;
        NoSub.Insert(true);

        Assert.AreEqual(
            0, TrigLog.Count(),
            'A table with no event subscriber must log nothing on Insert: the platform reports the event as unsubscribed.');
    end;

    // -- Arm 2: its twin, which HAS a subscriber, logs exactly one entry ---------------

    [Test]
    procedure Record_Insert_TableWithOneEventSubscriber_FiresOnce()
    var
        Sub: Record "ALT Subscribed Table";
        TrigLog: Record "ALT Trigger Log";
    begin
        Initialize();

        Sub.Init();
        Sub."Entry No." := 1;
        Sub.Value := 22;
        Sub.Insert(true);

        TrigLog.SetRange(TriggerName, 'SubscribedInsert');
        Assert.AreEqual(
            1, TrigLog.Count(),
            'OnAfterInsertEvent has exactly one subscriber for "ALT Subscribed Table", so exactly one entry must be logged.');
        Assert.IsTrue(TrigLog.FindFirst(), 'The logged entry must be retrievable.');
        Assert.AreEqual(
            22, TrigLog.NewIntegerValue,
            'The subscriber must observe the row it was called for: Value=22.');
    end;

    // -- Arm 3: the pair in ONE run -- the discriminating arm --------------------------

    [Test]
    procedure Record_Insert_SubscribedAndUnsubscribedInOneRun_OnlySubscribedFires()
    var
        NoSub: Record "ALT No Subscriber Table";
        Sub: Record "ALT Subscribed Table";
        TrigLog: Record "ALT Trigger Log";
    begin
        Initialize();

        NoSub.Init();
        NoSub."Entry No." := 1;
        NoSub.Value := 11;
        NoSub.Insert(true);

        Sub.Init();
        Sub."Entry No." := 1;
        Sub.Value := 22;
        Sub.Insert(true);

        // Both writes happened in one run against one log, so a platform that took the
        // trigger path for every table would show two entries here, not one.
        Assert.AreEqual(
            1, TrigLog.Count(),
            'Two inserts, one subscribed table and one unsubscribed: exactly one log entry must result.');

        TrigLog.SetRange(TriggerName, 'SubscribedInsert');
        Assert.AreEqual(
            1, TrigLog.Count(),
            'The single entry must be the subscribed table''s, not the unsubscribed one''s.');
        Assert.IsTrue(TrigLog.FindFirst(), 'The logged entry must be retrievable.');
        Assert.AreEqual(
            22, TrigLog.NewIntegerValue,
            'The logged entry must carry the subscribed table''s Value=22, not the unsubscribed table''s 11.');
    end;

    // -- Arm 4: an unsubscribed EVENT on a table that has a subscriber for another one --
    //
    // Arm 1 could pass on a platform that decided per TABLE rather than per (table,event).
    // "ALT Subscribed Table" is subscribed for OnAfterInsertEvent only, so a Modify must
    // still log nothing even though the table itself has a subscriber.

    [Test]
    procedure Record_Modify_EventWithNoSubscriberOnSubscribedTable_FiresNothing()
    var
        Sub: Record "ALT Subscribed Table";
        TrigLog: Record "ALT Trigger Log";
    begin
        Initialize();

        Sub.Init();
        Sub."Entry No." := 1;
        Sub.Value := 22;
        Sub.Insert(true);

        Assert.AreEqual(1, TrigLog.Count(), 'The Insert must have logged exactly one entry.');

        Sub.Value := 33;
        Sub.Modify(true);

        Assert.AreEqual(
            1, TrigLog.Count(),
            'OnAfterModifyEvent has no subscriber for this table, so Modify must add nothing: the platform decides per (table, event), not per table.');
    end;

    local procedure Start(var L: Codeunit "PA Ev Log")
    var
        R: Record "PA Ev Row";
    begin
        R.DeleteAll();
        L.Reset();
    end;

    [Test]
    procedure Insert_Events_TriggerFalseAndTrue()
    var
        O: Codeunit "Probe Observer";
        L: Codeunit "PA Ev Log";
        R: Record "PA Ev Row";
    begin
        Start(L);
        R.Id := 1;
        R.Insert(false);
        O.Observe('insert_false', L.Text());
        L.Reset();
        R.Id := 2;
        R.Insert(true);
        O.Observe('insert_true', L.Text());
        L.Reset();
        R.Id := 3;
        R.Insert();
        O.Observe('insert_default', L.Text());
        O.Expect('insert_false', 'order Alpha (codeunit 69806, declared 2nd of 3) ; sub BeforeInsert runtrigger=No sysid_null=No ; order Mid (codeunit 69806, declared 3rd of 3) ; order Zeta (codeunit 69806, declared 1st of 3) ; order codeunit 69807 ; sub AfterInsert runtrigger=No sysid_null=No ; stateful static subscriber counter=1 ; ');
        O.Expect('insert_true', 'order Alpha (codeunit 69806, declared 2nd of 3) ; sub BeforeInsert runtrigger=Yes sysid_null=No ; order Mid (codeunit 69806, declared 3rd of 3) ; order Zeta (codeunit 69806, declared 1st of 3) ; order codeunit 69807 ; trigger OnInsert: sysid_null=No xrec_sysid_null=No ; extA OnInsert ; extB OnInsert ; sub AfterInsert runtrigger=Yes sysid_null=No ; stateful static subscriber counter=1 ; ');
        O.Expect('insert_default', 'order Alpha (codeunit 69806, declared 2nd of 3) ; sub BeforeInsert runtrigger=No sysid_null=No ; order Mid (codeunit 69806, declared 3rd of 3) ; order Zeta (codeunit 69806, declared 1st of 3) ; order codeunit 69807 ; sub AfterInsert runtrigger=No sysid_null=No ; stateful static subscriber counter=1 ; ');
        O.Verify();
    end;

    local procedure Dump(SubscriberFunction: Text; SkipCalls: Boolean; var Count: Integer; var Calls: Integer): Text
    var
        Sub: Record "Event Subscription";
        RR: RecordRef;
        FR: FieldRef;
        i: Integer;
        R: Text;
    begin
        Sub.SetRange("Subscriber Codeunit ID", Codeunit::"LT ESR Subs");
        Sub.SetRange("Subscriber Function", SubscriberFunction);
        Count := Sub.Count();
        Calls := -1;
        if not Sub.FindFirst() then
            exit('');
        Calls := Sub."Number of Calls";
        RR.GetTable(Sub);
        for i := 1 to RR.FieldCount() do begin
            FR := RR.FieldIndex(i);
            if not (SkipCalls and (FR.Name = 'Number of Calls')) then
                R += FR.Name + '=' + Format(FR.Value) + ';';
        end;
        exit(R);
    end;

    local procedure Calls(SubscriberFunction: Text): Integer
    var
        Count: Integer;
        N: Integer;
    begin
        Dump(SubscriberFunction, true, Count, N);
        exit(N);
    end;

    [Test]
    procedure EventSubscription_TableAfterInsertRow()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT ESR Rec";
        Count: Integer;
        N: Integer;
        Before: Integer;
    begin
        Rec.DeleteAll();
        Before := Calls('OnTableAfterInsert');
        Rec.Id := 1;
        Rec.Insert(true);
        Observer.Observe('callsDelta', Format(Calls('OnTableAfterInsert') - Before));
        Observer.Observe('row', Dump('OnTableAfterInsert', true, Count, N));
        Observer.Observe('count', Format(Count));
        Observer.Expect('callsDelta', '1');
        Observer.Expect('row', 'Subscriber Codeunit ID=73671;Subscriber Function=OnTableAfterInsert;Event Type=Trigger;Publisher Object Type=Table;Publisher Object ID=73668;Published Function=OnAfterInsertEvent;Active=Yes;Error Information=;Originating Package ID={x};Originating App Name=AL Language Coverage Tests;Subscriber Instance=Static-Automatic;Active Manual Instances=0;');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure P146_Triggers_FailedInsertKeepsGlobal()
    var
        Observer: Codeunit "Probe Observer";
        R1: Record "LT P146 Base";
        R2: Record "LT P146 Base";
    begin
        R1.DeleteAll();
        R1.Code := 'A';
        R1.Insert(true);
        R2.Code := 'A';
        R2.Insert(true);
        Observer.Observe('duplicate insert', 'no error');
        Observer.Observe('r2 marker after failed insert', R2.ExtMarker());
        Observer.Observe('r2 counter after failed insert', Format(R2.ExtCounter()));
        asserterror R1.DeleteAll();
        Observer.ObserveError('af187');
        Observer.Expect('duplicate insert', 'no error');
        Observer.Expect('r2 marker after failed insert', '|base-insert|ext-insert');
        Observer.Expect('r2 counter after failed insert', '101');
        Observer.Expect('af187|text', 'The record in table LT P146 Base already exists. Identification fields and values: Code=''A''');
        Observer.Expect('af187|code', 'DB:RecordExists');
        Observer.Verify();
    end;

    local procedure ClearLog()
    var
        TrigLog: Record "ALT Trigger Log";
    begin
        TrigLog.DeleteAll();
    end;

    local procedure LogNames(): Text
    var
        TrigLog: Record "ALT Trigger Log";
        Result: Text;
    begin
        if TrigLog.FindSet() then
            repeat
                Result += TrigLog.TriggerName + '(' + Format(TrigLog.SourceEntryNo) + ') ';
            until TrigLog.Next() = 0;
        exit(Result);
    end;

    [Test]
    procedure TempRecord_InsertModifyDeleteRename_NoEvents()
    var
        Tmp: Record "ALT Triggered" temporary;
    begin
        ClearLog();
        Tmp."Entry No." := 1;
        Tmp.Insert(true);
        Observer.Observe('after_insert', LogNames());
        Tmp.Value := 5;
        Tmp.Modify(true);
        Observer.Observe('after_modify', LogNames());
        Tmp.Rename(2);
        Observer.Observe('after_rename', LogNames());
        Tmp.Delete(true);
        Observer.Observe('after_delete', LogNames());
        Observer.Expect('after_insert', 'TABLEONBEFOREINSERT(1) TABLEEXTONBEFOREINSERT(1) ONINSERT(1) TABLEEXTONINSERT(1) TABLEEXTONAFTERINSERT(1) TABLEONAFTERINSERT(1) ');
        Observer.Expect('after_modify', 'TABLEONBEFOREINSERT(1) TABLEEXTONBEFOREINSERT(1) ONINSERT(1) TABLEEXTONINSERT(1) TABLEEXTONAFTERINSERT(1) TABLEONAFTERINSERT(1) TABLEONBEFOREMODIFY(1) TABLEEXTONBEFOREMODIFY(1) ONMODIFY(1) TABLEEXTONMODIFY(1) TABLEEXTONAFTERMODIFY(1) TABLEONAFTERMODIFY(1) ');
        Observer.Expect('after_rename', 'TABLEONBEFOREINSERT(1) TABLEEXTONBEFOREINSERT(1) ONINSERT(1) TABLEEXTONINSERT(1) TABLEEXTONAFTERINSERT(1) TABLEONAFTERINSERT(1) TABLEONBEFOREMODIFY(1) TABLEEXTONBEFOREMODIFY(1) ONMODIFY(1) TABLEEXTONMODIFY(1) TABLEEXTONAFTERMODIFY(1) TABLEONAFTERMODIFY(1) TABLEONBEFORERENAME(2) TABLEEXTONBEFORERENAME(2) ONRENAME(2) TABLEEXTONRENAME(2) TABLEEXTONAFTERRENAME(2) TABLEONAFTERRENAME(2) ');
        Observer.Expect('after_delete', 'TABLEONBEFOREINSERT(1) TABLEEXTONBEFOREINSERT(1) ONINSERT(1) TABLEEXTONINSERT(1) TABLEEXTONAFTERINSERT(1) TABLEONAFTERINSERT(1) TABLEONBEFOREMODIFY(1) TABLEEXTONBEFOREMODIFY(1) ONMODIFY(1) TABLEEXTONMODIFY(1) TABLEEXTONAFTERMODIFY(1) TABLEONAFTERMODIFY(1) TABLEONBEFORERENAME(2) TABLEEXTONBEFORERENAME(2) ONRENAME(2) TABLEEXTONRENAME(2) TABLEEXTONAFTERRENAME(2) TABLEONAFTERRENAME(2) TABLEONBEFOREDELETE(2) TABLEEXTONBEFOREDELETE(2) ONDELETE(2) TABLEEXTONDELETE(2) TABLEEXTONAFTERDELETE(2) TABLEONAFTERDELETE(2) ');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    local procedure RowVersion_CheckedInsert_Body(var Observer: Codeunit "Probe Observer")
    var
        Steps: Codeunit "RVS Steps";
        Row: Record "RVS Row";
    begin
        Steps.Start(0);
        Row.Id := 1;
        if not Row.Insert() then
            Error('insert failed');
        Steps.Snap(Observer, 'checked1', Row.SystemRowVersion);
        Row.Id := 2;
        if not Row.Insert() then
            Error('insert failed');
        Steps.Snap(Observer, 'checked2', Row.SystemRowVersion);
        Steps.Next(Observer, 'after');
        Observer.Expect('checked1 last/prev', 'greater');
        Observer.Expect('checked1 last/row', 'same or greater');
        Observer.Expect('checked1 min/min0', 'same');
        Observer.Expect('checked1 min/last1', 'less');
        Observer.Expect('checked2 last/prev', 'greater');
        Observer.Expect('checked2 last/row', 'same or greater');
        Observer.Expect('checked2 min/min0', 'same');
        Observer.Expect('checked2 min/last1', 'less');
        Observer.Expect('after next/last1', 'same');
    end;

    [Test]
    procedure RowVersion_CheckedInsert()
    var
        Observer: Codeunit "Probe Observer";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write between two reads of LastUsedRowVersion; a run that
        // saw such a write is repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            RowVersion_CheckedInsert_Body(Observer);
            if TryVerify(Observer) then
                exit;
        end;
        Clear(Observer);
        RowVersion_CheckedInsert_Body(Observer);
        Observer.Verify();
    end;
}
