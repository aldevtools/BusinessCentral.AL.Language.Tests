// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-global-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (69160); XApp A tests/al-language-xapp-a/DlnXaLoginRelay.al (login subscriber 54500 that raises
//   OnLoginRelay, witness 54501, lower-app memo 54502); XApp B tests/al-language-xapp-b/DlnXbLoginMemos.al (memos 54510-54514,
//   trigger setup notes 54515, subscribers 54516); table 54528 below.
// Probe (al-runner issue 9977, probe A): what the test session finds in the globals of SingleInstance codeunits of a higher
//   dependency app (XApp B) that were changed during the login, before the first test. Cells:
//   - nested: XApp A's OnAfterLogin subscriber raises its own integration event, XApp B's subscriber of that event fills XApp B's
//     memos (and one memo of XApp A) vs direct: XApp B's own OnAfterLogin subscriber fills XApp B's memos;
//   - Boolean and Integer globals vs a Dictionary of [Integer, Boolean] global (the reporter's license cache) vs Dictionary of
//     [Code[20], Decimal], [Text, Text] and [Guid, Integer] globals;
//   - read in the first test of the codeunit (raw, before any fill call of the test), in the second test (after the first test
//     called the fill procedures and added a key), in the next test codeunit, and in XApp B's
//     GlobalTriggerManagement.OnAfterGetDatabaseTableTriggerSetup subscriber when a test writes a table the session has not asked for.
// BC result (27.5, 28.5, 29.0 identical): every change the login made stays. The first test sees each memo filled exactly once
//   (fill count 1), for the nested and the direct subscriber, for Boolean, Dictionary [Integer, Boolean], the typed Dictionaries, and
//   the memo in the lower app. Later tests and the next test codeunit see the same instance (no refill; a key added by a test stays).
//   The GlobalTriggerManagement subscriber sees the memos filled when a test writes a table the session has not asked for.
// Ask order (codeunit "LT DLN Ask Order", tests DLN_C01 to DLN_C03; the same on 27.5, 28.5 and 29.0 except the first ask for 130450,
//   see below): the subscriber of
//   GlobalTriggerManagement.OnAfterGetDatabaseTableTriggerSetup in XApp B numbers every ask in one sequence with the marks of the login.
//   Every ask before the login saw the four memos unfilled (the memos fill during the login, after those asks). The test session never asks
//   for tables 130450 and 130451 (Test Method Line) before the login; on 28.5 and 29.0 the first ask for each comes at the first write
//   to it, by a test, after the login, and sees all four memos filled. On 27.5 the first ask for 130450 comes after the login and before
//   the first test ("fill direct" is the last mark before it; who asks is not measured), so DLN_C01 reads one ask for 130450 and DLN_C02
//   adds one ask (130451) instead of two; the first ask for 130451 comes at the test's write on all three versions. A second write to the same table, and the next test, ask again for neither
//   (one ask per table in the session). Not measured: the state of Change Log Management's ChangeLogSetupRead (a local variable of
//   codeunit 423, not readable from AL), writes to these tables by the runner itself (only tests write them here).
// Not measured: a nested event raised by a login subscriber of an app that is not a dependency of the memo's app; a login subscriber
//   that fails; a memo global of a Record, temporary Record, JsonObject or interface type; a session other than the test runner's
//   (background sessions, page background tasks).
// BC versions: 27 - 29

table 54528 "LT DLN Fresh Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 54527 "LT DLN Reads"
{
    procedure ObserveAll(var Observer: Codeunit "Probe Observer")
    var
        Witness: Codeunit "LT DLN XA Login Witness";
        NestedBool: Codeunit "LT DLN XB Nested Bool Memo";
        NestedDict: Codeunit "LT DLN XB Nested Dict Memo";
        DirectBool: Codeunit "LT DLN XB Direct Bool Memo";
        DirectDict: Codeunit "LT DLN XB Direct Dict Memo";
        Typed: Codeunit "LT DLN XB Typed Memo";
        LowerDict: Codeunit "LT DLN XA Nested Dict Memo";
    begin
        Observer.Observe('login raised', Format(Witness.RawRaised()));
        Observer.Observe('nested bool initialized', Format(NestedBool.RawInitialized()));
        Observer.Observe('nested bool value', Format(NestedBool.RawValue()));
        Observer.Observe('nested bool fills', Format(NestedBool.RawFills()));
        Observer.Observe('nested dict count', Format(NestedDict.RawCount()));
        Observer.Observe('nested dict get', NestedDict.RawGet());
        Observer.Observe('nested dict fills', Format(NestedDict.RawFills()));
        Observer.Observe('direct bool initialized', Format(DirectBool.RawInitialized()));
        Observer.Observe('direct bool value', Format(DirectBool.RawValue()));
        Observer.Observe('direct bool fills', Format(DirectBool.RawFills()));
        Observer.Observe('direct dict count', Format(DirectDict.RawCount()));
        Observer.Observe('direct dict get', DirectDict.RawGet());
        Observer.Observe('direct dict fills', Format(DirectDict.RawFills()));
        Observer.Observe('typed code', Typed.RawCode());
        Observer.Observe('typed text', Typed.RawText());
        Observer.Observe('typed guid', Typed.RawGuid());
        Observer.Observe('typed fills', Format(Typed.RawFills()));
        Observer.Observe('lower dict count', Format(LowerDict.RawCount()));
        Observer.Observe('lower dict get', LowerDict.RawGet());
        Observer.Observe('lower dict fills', Format(LowerDict.RawFills()));
    end;
}

codeunit 54525 "LT DLN Login Memo A"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure DLN_01_FirstTest_RawRead()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "LT DLN Reads";
    begin
        Reads.ObserveAll(Observer);
        Observer.Expect('login raised', '1');
        Observer.Expect('nested bool initialized', 'Yes');
        Observer.Expect('nested bool value', 'Yes');
        Observer.Expect('nested bool fills', '1');
        Observer.Expect('nested dict count', '1');
        Observer.Expect('nested dict get', 'Yes');
        Observer.Expect('nested dict fills', '1');
        Observer.Expect('direct bool initialized', 'Yes');
        Observer.Expect('direct bool value', 'Yes');
        Observer.Expect('direct bool fills', '1');
        Observer.Expect('direct dict count', '1');
        Observer.Expect('direct dict get', 'Yes');
        Observer.Expect('direct dict fills', '1');
        Observer.Expect('typed code', '1:1.5');
        Observer.Expect('typed text', '1:login');
        Observer.Expect('typed guid', '1:7');
        Observer.Expect('typed fills', '1');
        Observer.Expect('lower dict count', '1');
        Observer.Expect('lower dict get', 'Yes');
        Observer.Expect('lower dict fills', '1');
        Observer.Verify();
    end;

    [Test]
    procedure DLN_02_FillCalls_ThenAddKey()
    var
        Observer: Codeunit "Probe Observer";
        NestedBool: Codeunit "LT DLN XB Nested Bool Memo";
        NestedDict: Codeunit "LT DLN XB Nested Dict Memo";
        DirectBool: Codeunit "LT DLN XB Direct Bool Memo";
        DirectDict: Codeunit "LT DLN XB Direct Dict Memo";
        Typed: Codeunit "LT DLN XB Typed Memo";
        LowerDict: Codeunit "LT DLN XA Nested Dict Memo";
    begin
        Observer.Observe('nested bool is on', Format(NestedBool.IsOn()));
        Observer.Observe('nested dict has access', Format(NestedDict.HasAccess()));
        Observer.Observe('direct bool is on', Format(DirectBool.IsOn()));
        Observer.Observe('direct dict has access', Format(DirectDict.HasAccess()));
        Typed.Fill();
        Observer.Observe('lower dict has access', Format(LowerDict.HasAccess()));
        Observer.Observe('nested bool fills', Format(NestedBool.RawFills()));
        Observer.Observe('nested dict fills', Format(NestedDict.RawFills()));
        Observer.Observe('direct bool fills', Format(DirectBool.RawFills()));
        Observer.Observe('direct dict fills', Format(DirectDict.RawFills()));
        Observer.Observe('typed fills', Format(Typed.RawFills()));
        Observer.Observe('lower dict fills', Format(LowerDict.RawFills()));
        NestedDict.AddKey(42);
        DirectDict.AddKey(42);
        Observer.Observe('nested dict count after add', Format(NestedDict.RawCount()));
        Observer.Observe('direct dict count after add', Format(DirectDict.RawCount()));
        Observer.Expect('nested bool is on', 'Yes');
        Observer.Expect('nested dict has access', 'Yes');
        Observer.Expect('direct bool is on', 'Yes');
        Observer.Expect('direct dict has access', 'Yes');
        Observer.Expect('lower dict has access', 'Yes');
        Observer.Expect('nested bool fills', '1');
        Observer.Expect('nested dict fills', '1');
        Observer.Expect('direct bool fills', '1');
        Observer.Expect('direct dict fills', '1');
        Observer.Expect('typed fills', '1');
        Observer.Expect('lower dict fills', '1');
        Observer.Expect('nested dict count after add', '2');
        Observer.Expect('direct dict count after add', '2');
        Observer.Verify();
    end;

    [Test]
    procedure DLN_03_NextTest_RawRead()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "LT DLN Reads";
    begin
        Reads.ObserveAll(Observer);
        Observer.Expect('login raised', '1');
        Observer.Expect('nested bool initialized', 'Yes');
        Observer.Expect('nested bool value', 'Yes');
        Observer.Expect('nested bool fills', '1');
        Observer.Expect('nested dict count', '2');
        Observer.Expect('nested dict get', 'Yes');
        Observer.Expect('nested dict fills', '1');
        Observer.Expect('direct bool initialized', 'Yes');
        Observer.Expect('direct bool value', 'Yes');
        Observer.Expect('direct bool fills', '1');
        Observer.Expect('direct dict count', '2');
        Observer.Expect('direct dict get', 'Yes');
        Observer.Expect('direct dict fills', '1');
        Observer.Expect('typed code', '1:1.5');
        Observer.Expect('typed text', '1:login');
        Observer.Expect('typed guid', '1:7');
        Observer.Expect('typed fills', '1');
        Observer.Expect('lower dict count', '1');
        Observer.Expect('lower dict get', 'Yes');
        Observer.Expect('lower dict fills', '1');
        Observer.Verify();
    end;

    [Test]
    procedure DLN_04_TriggerSetupSubscriber_Reads()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Codeunit "LT DLN XB GTM Seen";
        Subs: Codeunit "LT DLN XB Subs";
        Row: Record "LT DLN Fresh Row";
        CallsBefore: Integer;
    begin
        CallsBefore := Seen.RawCalls();
        Observer.Observe('asked before this test', Format(CallsBefore > 0));
        Observer.Observe('state now', Subs.State());
        Row.DeleteAll();
        Row."No." := 1;
        Row.Insert();
        Observer.Observe('asked for the fresh table', Format(Seen.RawCalls() > CallsBefore));
        Observer.Observe('state at that ask', Seen.RawLast());
        Observer.Expect('asked before this test', 'Yes');
        Observer.Expect('state now', 'nb1 nd1 db1 dd1');
        Observer.Expect('asked for the fresh table', 'Yes');
        Observer.Expect('state at that ask', 'nb1 nd1 db1 dd1');
        Observer.Verify();
    end;
}

codeunit 54526 "LT DLN Login Memo B"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure DLN_B01_NextCodeunit_RawRead()
    var
        Observer: Codeunit "Probe Observer";
        Reads: Codeunit "LT DLN Reads";
    begin
        Reads.ObserveAll(Observer);
        Observer.Expect('login raised', '1');
        Observer.Expect('nested bool initialized', 'Yes');
        Observer.Expect('nested bool value', 'Yes');
        Observer.Expect('nested bool fills', '1');
        Observer.Expect('nested dict count', '2');
        Observer.Expect('nested dict get', 'Yes');
        Observer.Expect('nested dict fills', '1');
        Observer.Expect('direct bool initialized', 'Yes');
        Observer.Expect('direct bool value', 'Yes');
        Observer.Expect('direct bool fills', '1');
        Observer.Expect('direct dict count', '2');
        Observer.Expect('direct dict get', 'Yes');
        Observer.Expect('direct dict fills', '1');
        Observer.Expect('typed code', '1:1.5');
        Observer.Expect('typed text', '1:login');
        Observer.Expect('typed guid', '1:7');
        Observer.Expect('typed fills', '1');
        Observer.Expect('lower dict count', '1');
        Observer.Expect('lower dict get', 'Yes');
        Observer.Expect('lower dict fills', '1');
        Observer.Verify();
    end;
}

codeunit 54523 "LT DLN Ask Order"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure WriteRow(TableId: Integer): Text
    var
        Ref: RecordRef;
    begin
        Ref.Open(TableId);
        Ref.Init();
        if Ref.Insert(true) then
            exit('inserted');
        exit('not inserted');
    end;

    [Test]
    procedure DLN_C01_OrderBeforeTheTest()
    var
        Observer: Codeunit "Probe Observer";
        Seq: Codeunit "LT DLN XA Seq";
    begin
        Observer.Observe('marks in order', Seq.MarkOrder());
        Observer.Observe('states of asks before login start', Seq.StatesBefore('login start'));
        Observer.Observe('asks for 130450', Format(Seq.AsksFor(130450)));
        Observer.Observe('asks for 130451', Format(Seq.AsksFor(130451)));
        Observer.Observe('first ask for 130450', Seq.FirstAskFor(130450));
        Observer.Observe('first ask for 130451', Seq.FirstAskFor(130451));
        Observer.Expect('marks in order', 'login start < fill nested < login end < fill direct');
        Observer.Expect('states of asks before login start', 'nb0 nd0 db0 dd0');
#if BC28PLUS
        Observer.Expect('asks for 130450', '0');
#else
        Observer.Expect('asks for 130450', '1');
#endif
        Observer.Expect('asks for 130451', '0');
#if BC28PLUS
        Observer.Expect('first ask for 130450', 'none');
#else
        Observer.Expect('first ask for 130450', 'after fill direct');
#endif
        Observer.Expect('first ask for 130451', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure DLN_C02_TestWritesTheRunnerTables()
    var
        Observer: Codeunit "Probe Observer";
        Seq: Codeunit "LT DLN XA Seq";
        Before: Integer;
    begin
        Before := Seq.AsksTotal();
        Observer.Observe('insert 130450', WriteRow(130450));
        Observer.Observe('insert 130451', WriteRow(130451));
        Observer.Observe('asks added', Format(Seq.AsksTotal() - Before));
        Observer.Observe('asks for 130450', Format(Seq.AsksFor(130450)));
        Observer.Observe('asks for 130451', Format(Seq.AsksFor(130451)));
        Observer.Observe('first ask for 130450', Seq.FirstAskFor(130450));
        Observer.Observe('first ask for 130451', Seq.FirstAskFor(130451));
        Observer.Observe('state at first ask for 130450', Seq.StateAtFirstAskFor(130450));
        Observer.Observe('state at first ask for 130451', Seq.StateAtFirstAskFor(130451));
        Observer.Observe('insert 130450 again', WriteRow(130450));
        Observer.Observe('asks for 130450 after again', Format(Seq.AsksFor(130450)));
        Observer.Expect('insert 130450', 'inserted');
        Observer.Expect('insert 130451', 'inserted');
#if BC28PLUS
        Observer.Expect('asks added', '2');
#else
        Observer.Expect('asks added', '1');
#endif
        Observer.Expect('asks for 130450', '1');
        Observer.Expect('asks for 130451', '1');
        Observer.Expect('first ask for 130450', 'after fill direct');
        Observer.Expect('first ask for 130451', 'after fill direct');
        Observer.Expect('state at first ask for 130450', 'nb1 nd1 db1 dd1');
        Observer.Expect('state at first ask for 130451', 'nb1 nd1 db1 dd1');
        Observer.Expect('insert 130450 again', 'inserted');
        Observer.Expect('asks for 130450 after again', '1');
        Observer.Verify();
    end;

    [Test]
    procedure DLN_C03_NextTest()
    var
        Observer: Codeunit "Probe Observer";
        Seq: Codeunit "LT DLN XA Seq";
    begin
        Observer.Observe('asks for 130450', Format(Seq.AsksFor(130450)));
        Observer.Observe('asks for 130451', Format(Seq.AsksFor(130451)));
        Observer.Observe('insert 130450', WriteRow(130450));
        Observer.Observe('asks for 130450 after insert', Format(Seq.AsksFor(130450)));
        Observer.Expect('asks for 130450', '1');
        Observer.Expect('asks for 130451', '1');
        Observer.Expect('insert 130450', 'inserted');
        Observer.Expect('asks for 130450 after insert', '1');
        Observer.Verify();
    end;
}
