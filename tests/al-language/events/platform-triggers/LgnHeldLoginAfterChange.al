// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner PR on the login held across test codeunits): what a later test codeunit sees after a codeunit with
//   RequiredTestIsolation = Disabled changed the login's rows, or what a table trigger setup depends on. Complements
//   LgnDisabledLoginWrites.al (all rows deleted) and LgnLoginSecondTable.al (a row modified or inserted, read under Codeunit and
//   Function isolation).
// Harness: as LgnDisabledLoginWrites.al. BC 28+ legs run the codeunits through the TestRunnerHub in ascending id order in one
//   session; the test codeunits exist only on BC 28+ (#if BC28PLUS).
// Fixture: this file's login subscriber ("System Initialization".OnAfterLogin, Web session only) writes three rows into each of six
//   tables and one row into "LGH Asked". Three tables are emptied and refilled by every login (a second login would undo a change),
//   three are filled only while empty (a second login would leave it). This file's setup subscriber answers for "LGH Asked"
//   (inserted by the login; true only while the switch row exists) and for "LGH Unasked" (always true).
// Cells: 85632 anchor (Disabled); 85633 Disabled changer (modifies a row, inserts a row, deletes one of three rows, adds the switch
//   row, commits); 85634, 85635, 85636 read under Disabled, Codeunit and Function isolation; 85637, 85638, 85639 read a changed value
//   in one test and use it in the next (global variable, SingleInstance codeunit, second table) under the three isolations.
// Measured on BC 28.5 (standalone app on a local BC on Linux, 2026-12-24):
//   - The login ran once for the session and not again. Both kinds of login tables read the same: the modified row, the added row
//     and the deletion stay for every later codeunit under all three isolations.
//   - "LGH Asked": no later codeunit asks for the setup again, and its insert trigger does not run, although the switch row is there
//     now: the login's answer is kept.
//   - "LGH Unasked": asked once, by the Disabled codeunit's insert; later codeunits do not ask again and the trigger runs. The
//     SingleInstance counters survive from codeunit to codeunit.
//   - The value read in the first test is there in the second through all three routes, under all three isolations. The second
//     table's row is committed in the first test and is still there under Function isolation.
// BC 27.5: not measured. The test codeunits exist only on BC 28+; the CI 27 legs have no TestRunnerHub.
// Object ids 85616-85639.
// BC versions: 27.5, 28.5, 29.0

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85616 "LGH Mark"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[30]) { }
        field(2; Value; Integer) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85617 "LGH Fill Mod"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85618 "LGH Fill Ins"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85619 "LGH Fill Del"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85620 "LGH Keep Mod"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85621 "LGH Keep Ins"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85622 "LGH Keep Del"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85623 "LGH Asked"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85624 "LGH Unasked"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85625 "LGH Switch"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Key"; Code[10]) { }
    }

    keys
    {
        key(PK; "Key") { Clustered = true; }
    }
}

// local object: written by this file's login subscriber or its test codeunits; must outlive the codeunit that wrote it
table 85626 "LGH Carry"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Val; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: the login subscriber of this file, Web session only. The "Fill" tables are emptied and written again by every login
// (a second login would restore a changed or deleted row and remove an added one); the "Keep" tables are written only while empty
// (a second login would leave a change as it is).
codeunit 85627 "LGH Login Subs"
{
    local procedure FillTable(TableNo: Integer; Again: Boolean)
    var
        RecRef: RecordRef;
        i: Integer;
    begin
        RecRef.Open(TableNo);
        if Again then
            RecRef.DeleteAll()
        else
            if not RecRef.IsEmpty() then
                exit;
        for i := 1 to 3 do begin
            RecRef.Init();
            RecRef.Field(1).Value := i;
            RecRef.Field(2).Value := 'login-r' + Format(i);
            RecRef.Insert();
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    var
        Asked: Record "LGH Asked";
        Counters: Codeunit "LGH Counters";
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        Counters.Add('LOGIN');
        FillTable(Database::"LGH Fill Mod", true);
        FillTable(Database::"LGH Fill Ins", true);
        FillTable(Database::"LGH Fill Del", true);
        FillTable(Database::"LGH Keep Mod", false);
        FillTable(Database::"LGH Keep Ins", false);
        FillTable(Database::"LGH Keep Del", false);
        Asked.Val := 'login';
        Asked.Insert(true);
    end;
}

// singleinstance-shared-on-purpose: the subject is what the one session the test runner uses for several test codeunits keeps: how
// often the login ran, how often the setup of this file's two tables was asked and how often their database insert trigger ran.
// Never reset; every test reads it relative to a mark.
codeunit 85628 "LGH Counters"
{
    SingleInstance = true;

    var
        Counts: Dictionary of [Text, Integer];

    procedure Add(Name: Text)
    begin
        Counts.Set(Name, Get(Name) + 1);
    end;

    procedure Get(Name: Text): Integer
    var
        Result: Integer;
    begin
        if Counts.Get(Name, Result) then
            exit(Result);
        exit(0);
    end;
}

// local object: answers the setup ask for this file's two tables only and counts the asks and the trigger runs. The answer for
// "LGH Asked" (the login inserts into it) is true only while the switch row exists; the answer for "LGH Unasked" is always true.
codeunit 85629 "LGH Setup Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        Switch: Record "LGH Switch";
        Counters: Codeunit "LGH Counters";
    begin
        case TableId of
            Database::"LGH Asked":
                begin
                    Counters.Add('ASK ASKED');
                    OnDatabaseInsert := Switch.Get('ON');
                end;
            Database::"LGH Unasked":
                begin
                    Counters.Add('ASK UNASKED');
                    OnDatabaseInsert := true;
                end;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseInsert', '', false, false)]
    local procedure Ran(RecRef: RecordRef)
    var
        Counters: Codeunit "LGH Counters";
    begin
        case RecRef.Number() of
            Database::"LGH Asked":
                Counters.Add('RAN ASKED');
            Database::"LGH Unasked":
                Counters.Add('RAN UNASKED');
        end;
    end;
}

// The reads and writes the test codeunits of this file share.
codeunit 85630 "LGH Probe"
{
    procedure Put(MarkKey: Code[30]; NewValue: Integer)
    var
        Mark: Record "LGH Mark";
    begin
        if not Mark.Get(MarkKey) then begin
            Mark."Key" := MarkKey;
            Mark.Insert();
        end;
        Mark.Value := NewValue;
        Mark.Modify();
    end;

    procedure Get(MarkKey: Code[30]): Integer
    var
        Mark: Record "LGH Mark";
    begin
        if Mark.Get(MarkKey) then
            exit(Mark.Value);
        exit(-1);
    end;

    local procedure Digest(TableNo: Integer): Text
    var
        RecRef: RecordRef;
        Result: Text;
    begin
        RecRef.Open(TableNo);
        Result := Format(RecRef.Count()) + ':';
        if RecRef.FindSet() then
            repeat
                Result += Format(RecRef.Field(1).Value) + '=' + Format(RecRef.Field(2).Value) + ';';
            until RecRef.Next() = 0;
        exit(Result);
    end;

    procedure ObserveRows(var Observer: Codeunit "Probe Observer")
    var
        Counters: Codeunit "LGH Counters";
    begin
        Observer.Observe('same session as the anchor', Format(SessionId() = Get('SESSION')));
        Observer.Observe('login runs since the anchor', Format(Counters.Get('LOGIN') - Get('LOGINS')));
        Observer.Observe('modified, login refills', Digest(Database::"LGH Fill Mod"));
        Observer.Observe('inserted, login refills', Digest(Database::"LGH Fill Ins"));
        Observer.Observe('one deleted, login refills', Digest(Database::"LGH Fill Del"));
        Observer.Observe('modified, login keeps', Digest(Database::"LGH Keep Mod"));
        Observer.Observe('inserted, login keeps', Digest(Database::"LGH Keep Ins"));
        Observer.Observe('one deleted, login keeps', Digest(Database::"LGH Keep Del"));
    end;

    // One insert into a table of the setup subscriber: the counters as the test finds them, and what the insert adds to them.
    procedure ObserveInsert(var Observer: Codeunit "Probe Observer"; Asked: Boolean)
    var
        AskedRow: Record "LGH Asked";
        UnaskedRow: Record "LGH Unasked";
        Switch: Record "LGH Switch";
        Counters: Codeunit "LGH Counters";
        Name: Text;
        Asks: Integer;
        Runs: Integer;
    begin
        if Asked then
            Name := 'ASKED'
        else
            Name := 'UNASKED';
        Asks := Counters.Get('ASK ' + Name);
        Runs := Counters.Get('RAN ' + Name);
        Observer.Observe('switch row there', Format(Switch.Get('ON')));
        Observer.Observe('asks before the insert', Format(Asks));
        Observer.Observe('trigger runs before the insert', Format(Runs));
        if Asked then
            AskedRow.Insert(true)
        else
            UnaskedRow.Insert(true);
        Observer.Observe('asks added by the insert', Format(Counters.Get('ASK ' + Name) - Asks));
        Observer.Observe('trigger runs added by the insert', Format(Counters.Get('RAN ' + Name) - Runs));
    end;
}

// singleinstance-shared-on-purpose: the subject is whether a value one test leaves in the session reaches the next test of the
// codeunit; each first test clears it before it writes it.
codeunit 85631 "LGH Carry Holder"
{
    SingleInstance = true;

    var
        Held: Text;

    procedure Set(NewValue: Text)
    begin
        Held := NewValue;
    end;

    procedure Get(): Text
    begin
        exit(Held);
    end;
}

#if BC28PLUS

codeunit 85632 "LGH Anchor"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "LGH Probe";
        Counters: Codeunit "LGH Counters";

    [Test]
    procedure LGH_Anchor_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.Put('SESSION', SessionId());
        Probe.Put('LOGINS', Counters.Get('LOGIN'));
        Commit();
        Observer.Observe('login runs so far', Format(Counters.Get('LOGIN')));
        Observer.Observe('asks of the table the login inserts into', Format(Counters.Get('ASK ASKED')));
        Observer.Observe('asks of the other table', Format(Counters.Get('ASK UNASKED')));
        Probe.ObserveRows(Observer);
        Observer.Expect('login runs so far', '1');
        Observer.Expect('asks of the table the login inserts into', '1');
        Observer.Expect('asks of the other table', '0');
        Observer.Expect('same session as the anchor', 'Yes');
        Observer.Expect('login runs since the anchor', '0');
        Observer.Expect('modified, login refills', '3:1=login-r1;2=login-r2;3=login-r3;');
        Observer.Expect('inserted, login refills', '3:1=login-r1;2=login-r2;3=login-r3;');
        Observer.Expect('one deleted, login refills', '3:1=login-r1;2=login-r2;3=login-r3;');
        Observer.Expect('modified, login keeps', '3:1=login-r1;2=login-r2;3=login-r3;');
        Observer.Expect('inserted, login keeps', '3:1=login-r1;2=login-r2;3=login-r3;');
        Observer.Expect('one deleted, login keeps', '3:1=login-r1;2=login-r2;3=login-r3;');
        Observer.Verify();
    end;
}

codeunit 85633 "LGH Changer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "LGH Probe";
        RModify: Record "LGH Fill Mod";
        RInsert: Record "LGH Fill Ins";
        RDelete: Record "LGH Fill Del";
        KModify: Record "LGH Keep Mod";
        KInsert: Record "LGH Keep Ins";
        KDelete: Record "LGH Keep Del";
        Switch: Record "LGH Switch";

    [Test]
    procedure LGH_Change_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RModify.Get(2);
        RModify.Val := 'changed';
        RModify.Modify();
        RInsert."No." := 4;
        RInsert.Val := 'added';
        RInsert.Insert();
        RDelete.Get(2);
        RDelete.Delete();
        KModify.Get(2);
        KModify.Val := 'changed';
        KModify.Modify();
        KInsert."No." := 4;
        KInsert.Val := 'added';
        KInsert.Insert();
        KDelete.Get(2);
        KDelete.Delete();
        Switch."Key" := 'ON';
        Switch.Insert();
        Commit();
        Probe.ObserveRows(Observer);
        Observer.Expect('same session as the anchor', 'Yes');
        Observer.Expect('login runs since the anchor', '0');
        Observer.Expect('modified, login refills', '3:1=login-r1;2=changed;3=login-r3;');
        Observer.Expect('inserted, login refills', '4:1=login-r1;2=login-r2;3=login-r3;4=added;');
        Observer.Expect('one deleted, login refills', '2:1=login-r1;3=login-r3;');
        Observer.Expect('modified, login keeps', '3:1=login-r1;2=changed;3=login-r3;');
        Observer.Expect('inserted, login keeps', '4:1=login-r1;2=login-r2;3=login-r3;4=added;');
        Observer.Expect('one deleted, login keeps', '2:1=login-r1;3=login-r3;');
        Observer.Verify();
    end;

    [Test]
    procedure LGH_Change_InsertAsked()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveInsert(Observer, true);
        Observer.Expect('switch row there', 'Yes');
        Observer.Expect('asks before the insert', '1');
        Observer.Expect('trigger runs before the insert', '0');
        Observer.Expect('asks added by the insert', '0');
        Observer.Expect('trigger runs added by the insert', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LGH_Change_InsertUnasked()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveInsert(Observer, false);
        Observer.Expect('switch row there', 'Yes');
        Observer.Expect('asks before the insert', '0');
        Observer.Expect('trigger runs before the insert', '0');
        Observer.Expect('asks added by the insert', '1');
        Observer.Expect('trigger runs added by the insert', '1');
        Observer.Verify();
    end;
}

codeunit 85634 "LGH Read Disabled"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "LGH Probe";

    [Test]
    procedure LGH_Disabled_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveRows(Observer);
        Observer.Expect('same session as the anchor', 'Yes');
        Observer.Expect('login runs since the anchor', '0');
        Observer.Expect('modified, login refills', '3:1=login-r1;2=changed;3=login-r3;');
        Observer.Expect('inserted, login refills', '4:1=login-r1;2=login-r2;3=login-r3;4=added;');
        Observer.Expect('one deleted, login refills', '2:1=login-r1;3=login-r3;');
        Observer.Expect('modified, login keeps', '3:1=login-r1;2=changed;3=login-r3;');
        Observer.Expect('inserted, login keeps', '4:1=login-r1;2=login-r2;3=login-r3;4=added;');
        Observer.Expect('one deleted, login keeps', '2:1=login-r1;3=login-r3;');
        Observer.Verify();
    end;

    [Test]
    procedure LGH_Disabled_InsertAsked()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveInsert(Observer, true);
        Observer.Expect('switch row there', 'Yes');
        Observer.Expect('asks before the insert', '1');
        Observer.Expect('trigger runs before the insert', '0');
        Observer.Expect('asks added by the insert', '0');
        Observer.Expect('trigger runs added by the insert', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LGH_Disabled_InsertUnasked()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveInsert(Observer, false);
        Observer.Expect('switch row there', 'Yes');
        Observer.Expect('asks before the insert', '1');
        Observer.Expect('trigger runs before the insert', '1');
        Observer.Expect('asks added by the insert', '0');
        Observer.Expect('trigger runs added by the insert', '1');
        Observer.Verify();
    end;
}

codeunit 85635 "LGH Read Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    var
        Probe: Codeunit "LGH Probe";

    [Test]
    procedure LGH_Codeunit_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveRows(Observer);
        Observer.Expect('same session as the anchor', 'Yes');
        Observer.Expect('login runs since the anchor', '0');
        Observer.Expect('modified, login refills', '3:1=login-r1;2=changed;3=login-r3;');
        Observer.Expect('inserted, login refills', '4:1=login-r1;2=login-r2;3=login-r3;4=added;');
        Observer.Expect('one deleted, login refills', '2:1=login-r1;3=login-r3;');
        Observer.Expect('modified, login keeps', '3:1=login-r1;2=changed;3=login-r3;');
        Observer.Expect('inserted, login keeps', '4:1=login-r1;2=login-r2;3=login-r3;4=added;');
        Observer.Expect('one deleted, login keeps', '2:1=login-r1;3=login-r3;');
        Observer.Verify();
    end;

    [Test]
    procedure LGH_Codeunit_InsertAsked()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveInsert(Observer, true);
        Observer.Expect('switch row there', 'Yes');
        Observer.Expect('asks before the insert', '1');
        Observer.Expect('trigger runs before the insert', '0');
        Observer.Expect('asks added by the insert', '0');
        Observer.Expect('trigger runs added by the insert', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LGH_Codeunit_InsertUnasked()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveInsert(Observer, false);
        Observer.Expect('switch row there', 'Yes');
        Observer.Expect('asks before the insert', '1');
        Observer.Expect('trigger runs before the insert', '2');
        Observer.Expect('asks added by the insert', '0');
        Observer.Expect('trigger runs added by the insert', '1');
        Observer.Verify();
    end;
}

codeunit 85636 "LGH Read Function"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Probe: Codeunit "LGH Probe";

    [Test]
    procedure LGH_Function_Rows()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveRows(Observer);
        Observer.Expect('same session as the anchor', 'Yes');
        Observer.Expect('login runs since the anchor', '0');
        Observer.Expect('modified, login refills', '3:1=login-r1;2=changed;3=login-r3;');
        Observer.Expect('inserted, login refills', '4:1=login-r1;2=login-r2;3=login-r3;4=added;');
        Observer.Expect('one deleted, login refills', '2:1=login-r1;3=login-r3;');
        Observer.Expect('modified, login keeps', '3:1=login-r1;2=changed;3=login-r3;');
        Observer.Expect('inserted, login keeps', '4:1=login-r1;2=login-r2;3=login-r3;4=added;');
        Observer.Expect('one deleted, login keeps', '2:1=login-r1;3=login-r3;');
        Observer.Verify();
    end;

    [Test]
    procedure LGH_Function_InsertAsked()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveInsert(Observer, true);
        Observer.Expect('switch row there', 'Yes');
        Observer.Expect('asks before the insert', '1');
        Observer.Expect('trigger runs before the insert', '0');
        Observer.Expect('asks added by the insert', '0');
        Observer.Expect('trigger runs added by the insert', '0');
        Observer.Verify();
    end;

    [Test]
    procedure LGH_Function_InsertUnasked()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Probe.ObserveInsert(Observer, false);
        Observer.Expect('switch row there', 'Yes');
        Observer.Expect('asks before the insert', '1');
        Observer.Expect('trigger runs before the insert', '3');
        Observer.Expect('asks added by the insert', '0');
        Observer.Expect('trigger runs added by the insert', '1');
        Observer.Verify();
    end;
}

codeunit 85637 "LGH Carry Disabled"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Probe: Codeunit "LGH Probe";
        Row: Record "LGH Fill Mod";
        Carry: Record "LGH Carry";
        Holder: Codeunit "LGH Carry Holder";
        Note: Text;

    [Test]
    procedure LGH_CarryDisabled_1_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Holder.Set('');
        if Carry.Get(1) then
            Carry.Delete();
        Row.Get(2);
        Note := Row.Val;
        Holder.Set(Row.Val);
        Carry."No." := 1;
        Carry.Val := Row.Val;
        Carry.Insert();
        Commit();
        Observer.Observe('read in the first test', Note);
        Observer.Expect('read in the first test', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure LGH_CarryDisabled_2_Use()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('global variable', Note);
        Observer.Observe('SingleInstance codeunit', Holder.Get());
        Observer.Observe('second table row there', Format(Carry.Get(1)));
        Observer.Observe('second table', Carry.Val);
        Observer.Expect('global variable', 'changed');
        Observer.Expect('SingleInstance codeunit', 'changed');
        Observer.Expect('second table row there', 'Yes');
        Observer.Expect('second table', 'changed');
        Observer.Verify();
    end;
}

codeunit 85638 "LGH Carry Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    var
        Probe: Codeunit "LGH Probe";
        Row: Record "LGH Fill Mod";
        Carry: Record "LGH Carry";
        Holder: Codeunit "LGH Carry Holder";
        Note: Text;

    [Test]
    procedure LGH_CarryCodeunit_1_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Holder.Set('');
        if Carry.Get(1) then
            Carry.Delete();
        Row.Get(2);
        Note := Row.Val;
        Holder.Set(Row.Val);
        Carry."No." := 1;
        Carry.Val := Row.Val;
        Carry.Insert();
        Commit();
        Observer.Observe('read in the first test', Note);
        Observer.Expect('read in the first test', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure LGH_CarryCodeunit_2_Use()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('global variable', Note);
        Observer.Observe('SingleInstance codeunit', Holder.Get());
        Observer.Observe('second table row there', Format(Carry.Get(1)));
        Observer.Observe('second table', Carry.Val);
        Observer.Expect('global variable', 'changed');
        Observer.Expect('SingleInstance codeunit', 'changed');
        Observer.Expect('second table row there', 'Yes');
        Observer.Expect('second table', 'changed');
        Observer.Verify();
    end;
}

codeunit 85639 "LGH Carry Function"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Probe: Codeunit "LGH Probe";
        Row: Record "LGH Fill Mod";
        Carry: Record "LGH Carry";
        Holder: Codeunit "LGH Carry Holder";
        Note: Text;

    [Test]
    procedure LGH_CarryFunction_1_Read()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Holder.Set('');
        if Carry.Get(1) then
            Carry.Delete();
        Row.Get(2);
        Note := Row.Val;
        Holder.Set(Row.Val);
        Carry."No." := 1;
        Carry.Val := Row.Val;
        Carry.Insert();
        Commit();
        Observer.Observe('read in the first test', Note);
        Observer.Expect('read in the first test', 'changed');
        Observer.Verify();
    end;

    [Test]
    procedure LGH_CarryFunction_2_Use()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('global variable', Note);
        Observer.Observe('SingleInstance codeunit', Holder.Get());
        Observer.Observe('second table row there', Format(Carry.Get(1)));
        Observer.Observe('second table', Carry.Val);
        Observer.Expect('global variable', 'changed');
        Observer.Expect('SingleInstance codeunit', 'changed');
        Observer.Expect('second table row there', 'Yes');
        Observer.Expect('second table', 'changed');
        Observer.Verify();
    end;
}

#endif
