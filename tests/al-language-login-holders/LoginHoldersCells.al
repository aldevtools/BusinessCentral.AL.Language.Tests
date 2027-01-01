// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
//   (OnAfterLogin of codeunit "System Initialization"; GetDatabaseTableTriggerSetup and OnDatabaseModify of codeunit
//   "Global Triggers"; OnAfterModifyEvent of a table)
// Scope: in-scope
// Fixtures used: tests/al-language-login-holders-fixture (the "LFC" objects).
// Probe: al-runner issue 10624; corpus issue 3110. What a test reads of a dependency app's SingleInstance codeunit that the
//   app's login changed, when another app's subscribers change it too, and for further shapes of its globals.
//   This test app plays the other app.
// Cells: c1 changed only by another app's setup subscriber, in the ask that the login's insert causes; c2 filled by the
//   own setup subscriber on an earlier ask (table 9008) and changed by another app's setup subscriber; c3 changed only by
//   the login subscriber; c3b by the own setup subscriber and the login subscriber; c4a by the login and another app's
//   subscriber of the modify of the row the login writes (global trigger, table event); c4b of an event the own app
//   publishes from its login; g1..g8 globals that only the login changes; w1, w2 caches behind a wrapper.
// The CI job test-login-holders publishes this app and its fixture alone, on a database no one logged in to. Both app.json
//   name `application`, so the Base Application is installed. The values are those of the first session, in which this
//   codeunit and "LFH T First Session" run.
// Not measured: a second session; a test that changes a holder before it is read; a cache that an earlier setup ask fills
//   (its count follows the number of tables asked in the session); Text globals of the holders that other apps change.
// BC versions: 27 - 29

enumextension 98310 "LFC Ext Extended Ext" extends "LFC Ext Extended"
{
    value(98310; Extra) { }
}

// The other app's subscribers.
codeunit 98313 "LFC Other App"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        OtherOnly: Codeunit "LFC Holder Other Only";
        AskAndOther: Codeunit "LFC Holder Ask And Other";
    begin
        case TableId of
            Database::"LFC Other Ask Row":
                OtherOnly.Add('OTHERASK');
            Database::"LFC Fill Ask Row":
                AskAndOther.Add('OTHERASK');
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseModify', '', false, false)]
    local procedure OnModify(RecRef: RecordRef)
    var
        GlobalModify: Codeunit "LFC Holder Global Modify";
    begin
        if RecRef.Number() = Database::"LFC Global Modify Row" then
            GlobalModify.Add('OTHERMODIFY');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LFC Table Modify Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAfterModify(var Rec: Record "LFC Table Modify Row"; var xRec: Record "LFC Table Modify Row"; RunTrigger: Boolean)
    var
        TableModify: Codeunit "LFC Holder Table Modify";
    begin
        TableModify.Add('OTHERMODIFY');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LFC Login Cells", 'OnAfterLoginCells', '', false, false)]
    local procedure OnOwnEvent()
    var
        OwnEvent: Codeunit "LFC Holder Own Event";
    begin
        OwnEvent.Add('OTHEREVENT');
    end;
}

codeunit 98312 "LFC T Login Holders"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure T01_ChangedOnlyByAnotherAppsSetupSubscriber()
    var
        Holder: Codeunit "LFC Holder Other Only";
    begin
        Check('c1', Holder.Dump(), '1:+OTHERASK');
    end;

    [Test]
    procedure T02_FilledByAnAskAndChangedByAnotherApp()
    var
        Holder: Codeunit "LFC Holder Ask And Other";
    begin
        Check('c2', Holder.Dump(), '2:+OWNASK9008+OTHERASK');
    end;

    [Test]
    procedure T03_ChangedOnlyByTheLoginSubscriber()
    var
        Holder: Codeunit "LFC Holder Login Only";
    begin
        Check('c3', Holder.Dump(), '1:+LOGIN');
    end;

    [Test]
    procedure T04_ChangedByTheOwnAskAndTheLogin()
    var
        Holder: Codeunit "LFC Holder Own Ask And Login";
    begin
        Check('c3b', Holder.Dump(), '2:+OWNASK+LOGIN');
    end;

    [Test]
    procedure T05_ChangedByAnotherAppsGlobalModifySubscriber()
    var
        Holder: Codeunit "LFC Holder Global Modify";
    begin
        Check('c4a global', Holder.Dump(), '2:+LOGIN+OTHERMODIFY');
    end;

    [Test]
    procedure T06_ChangedByAnotherAppsTableModifySubscriber()
    var
        Holder: Codeunit "LFC Holder Table Modify";
    begin
        Check('c4a table', Holder.Dump(), '2:+LOGIN+OTHERMODIFY');
    end;

    [Test]
    procedure T07_ChangedByAnotherAppsSubscriberOfAnOwnEvent()
    var
        Holder: Codeunit "LFC Holder Own Event";
    begin
        Check('c4b', Holder.Dump(), '2:+LOGIN+OTHEREVENT');
    end;

    [Test]
    procedure T08_ListOfAnotherAppsEnum()
    var
        Holder: Codeunit "LFC Globals Other Enum";
    begin
        Check('g1', Holder.State(), 'No,No,Yes,0');
    end;

    [Test]
    procedure T09_IntegerNextToTheList()
    var
        Holder: Codeunit "LFC Globals Integer";
    begin
        Check('g2', Holder.State(), 'No,No,Yes,0');
    end;

    [Test]
    procedure T10_ListOfAnExtendedEnum()
    var
        Holder: Codeunit "LFC Globals Extended Enum";
    begin
        Check('g3', Holder.State(), 'No,No,Yes,0');
    end;

    [Test]
    procedure T11_SixthBoolean()
    var
        Holder: Codeunit "LFC Globals Sixth Boolean";
    begin
        Check('g4', Holder.State(), 'No,No,Yes,0');
    end;

    [Test]
    procedure T12_SecondList()
    var
        Holder: Codeunit "LFC Globals Two Lists";
    begin
        Check('g5', Holder.State(), 'No,No,Yes,0,0');
    end;

    [Test]
    procedure T13_SecondAndThirdList()
    var
        Holder: Codeunit "LFC Globals Three Lists";
    begin
        Check('g6', Holder.State(), 'No,No,Yes,0,0,0');
    end;

    [Test]
    procedure T14_ListOfAnExtensibleEnum()
    var
        Holder: Codeunit "LFC Globals Extensible Enum";
    begin
        Check('g7', Holder.State(), 'No,No,Yes,0');
    end;

    [Test]
    procedure T15_ListOfAnEnumWithoutExtensible()
    var
        Holder: Codeunit "LFC Globals Open Enum";
    begin
        Check('g8', Holder.State(), 'No,No,Yes,0');
    end;

    [Test]
    procedure T16_CacheBehindAWrapperThatDoesMore()
    var
        Cache: Codeunit "LFC Wrapper Cache";
    begin
        Check('w1', Cache.State(), 'Yes,No,Yes,No;0;0;Company Name: ''''');
    end;

    [Test]
    procedure T17_CacheReadInTheLoginBeforeItsFill()
    var
        Cache: Codeunit "LFC Wrapper Cache Peeked";
    begin
        Check('w2 before the write', Cache.AtPeek(), 'Yes,No,Yes,No;0;0;Company Name: ''''');
        Check('w2 in the test', Cache.State(), 'Yes,No,Yes,No;0;0;Company Name: ''''');
    end;

    local procedure Check(Cell: Text; Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('%1: expected <%2>, got <%3>.', Cell, Expected, Actual);
    end;
}
