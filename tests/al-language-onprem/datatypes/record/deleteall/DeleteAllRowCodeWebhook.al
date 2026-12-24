// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-deleteall-method
// Scope: in-scope (OnPrem app: table "API Webhook Subscription" has scope OnPrem, AL0296 in the Cloud app)
// Fixtures used: Probe Observer (codeunit 69160), SH Trace (codeunit 53001); own table 98965, static subscriber codeunit 98966 (events of the
//   own table only), test codeunit 98967.
// local object: the OnDelete trigger and the subscribers of the own table make the reads whose effect on the order of DeleteAll is under test.
// Area: row code of a DeleteAll over three rows that reads the platform table "API Webhook Subscription": IsEmpty, IsEmpty with a filter,
//   Count, FindSet and IsEmpty through a RecordRef, at 4 places (OnBeforeDeleteEvent, OnDelete, OnDatabaseDelete, OnAfterDeleteEvent),
//   Ascending(false) and ascending. DeleteAll(true) at every place; DeleteAll(false) only descending with the read in OnDatabaseDelete.
//   The platform table is expected to be empty: the tests do not write it, and a row in it changes what the reads log, so the tests fail.
//   Base Application's own subscriber of OnDatabaseDelete makes the plain IsEmpty.
//   The same with app tables: codeunit 90667 "DRO Probe", RowCodeReads_*.
// Fact: a read in the row code does not change the order: descending gives rows 3,2,1, ascending 1,2,3, each row's code before the next row.
// Probe: observed on BC 28.5 (BC on Linux); BC 27.5 and 29.0 by the corpus CI.
// BC versions: 27, 28, 29

table 98965 "DRO Webhook Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Place; Text[1]) { }
        field(3; Kind; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnDelete()
    var
        Subs: Codeunit "DRO Webhook Subs";
    begin
        Subs.RunAt('T', Rec);
    end;
}

codeunit 98966 "DRO Webhook Subs"
{
    var
        Log: Codeunit "SH Trace";

    // One step of the row code: logs the step and the row; at the row's own place it also reads and logs what it read.
    procedure RunAt(Place: Text; var Row: Record "DRO Webhook Row")
    begin
        if Row.Place = Place then
            Log.Add(Place + Format(Row.Id) + '=' + ReadNow(Row))
        else
            Log.Add(Place + Format(Row.Id));
    end;

    local procedure ReadNow(var Row: Record "DRO Webhook Row") Result: Text
    var
        Webhook: Record "API Webhook Subscription";
        RecRef: RecordRef;
    begin
        case Row.Kind of
            'webhook isempty':
                Result := Format(Webhook.IsEmpty(), 0, 9);
            'webhook filtered isempty':
                begin
                    Webhook.SetRange("Source Table Id", 1);
                    Result := Format(Webhook.IsEmpty(), 0, 9);
                end;
            'webhook count':
                Result := Format(Webhook.Count());
            'webhook findset':
                Result := Format(Webhook.FindSet(), 0, 9);
            'webhook recordref isempty':
                begin
                    RecRef.Open(Database::"API Webhook Subscription");
                    Result := Format(RecRef.IsEmpty(), 0, 9);
                end;
            else
                Error('no such kind of read: %1', Row.Kind);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"DRO Webhook Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDelete(var Rec: Record "DRO Webhook Row"; RunTrigger: Boolean)
    begin
        RunAt('B', Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"DRO Webhook Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDelete(var Rec: Record "DRO Webhook Row"; RunTrigger: Boolean)
    begin
        RunAt('A', Rec);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnGetSetup(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    begin
        if TableId = Database::"DRO Webhook Row" then
            OnDatabaseDelete := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'OnDatabaseDelete', '', false, false)]
    local procedure OnDatabaseDelete(RecRef: RecordRef)
    var
        Row: Record "DRO Webhook Row";
    begin
        if RecRef.Number() <> Database::"DRO Webhook Row" then
            exit;
        RecRef.SetTable(Row);
        RunAt('d', Row);
    end;
}

codeunit 98967 "DRO Webhook Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SH Trace";

    // Three rows whose row code makes the read Kind at Place (B OnBeforeDeleteEvent, T OnDelete, d OnDatabaseDelete, A OnAfterDeleteEvent).
    local procedure SeedReads(Place: Text; Kind: Text)
    var
        Row: Record "DRO Webhook Row";
        i: Integer;
    begin
        Row.DeleteAll(false);
        for i := 1 to 3 do begin
            Row.Init();
            Row.Id := i;
            Row.Place := CopyStr(Place, 1, MaxStrLen(Row.Place));
            Row.Kind := CopyStr(Kind, 1, MaxStrLen(Row.Kind));
            Row.Insert(false);
        end;
        Log.Reset();
        Log.SetSeparator(',', true);
    end;

    // DeleteAll(true) descending and ascending with the read at each place, and DeleteAll(false) descending with it in OnDatabaseDelete.
    local procedure ObserveReads(Kind: Text; var Observer: Codeunit "Probe Observer")
    var
        Row: Record "DRO Webhook Row";
        Place: Text;
        Places: List of [Text];
        Left: Integer;
    begin
        Places := 'B,T,d,A'.Split(',');
        foreach Place in Places do begin
            SeedReads(Place, Kind);
            Clear(Row);
            Row.Ascending(false);
            Row.DeleteAll(true);
            Observer.Observe(Place + '_descending', Log.Take());
            Left += Row.Count();

            SeedReads(Place, Kind);
            Clear(Row);
            Row.DeleteAll(true);
            Observer.Observe(Place + '_ascending', Log.Take());
            Left += Row.Count();
        end;

        SeedReads('d', Kind);
        Clear(Row);
        Row.Ascending(false);
        Row.DeleteAll(false);
        Observer.Observe('d_false_descending', Log.Take());
        Left += Row.Count();
        Observer.Observe('left', Format(Left));
    end;

    [Test]
    procedure RowCodeReads_WebhookIsEmpty_Order()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveReads('webhook isempty', Observer);
        Observer.Expect('B_descending', 'B3=true,T3,d3,A3,B2=true,T2,d2,A2,B1=true,T1,d1,A1');
        Observer.Expect('B_ascending', 'B1=true,T1,d1,A1,B2=true,T2,d2,A2,B3=true,T3,d3,A3');
        Observer.Expect('T_descending', 'B3,T3=true,d3,A3,B2,T2=true,d2,A2,B1,T1=true,d1,A1');
        Observer.Expect('T_ascending', 'B1,T1=true,d1,A1,B2,T2=true,d2,A2,B3,T3=true,d3,A3');
        Observer.Expect('d_descending', 'B3,T3,d3=true,A3,B2,T2,d2=true,A2,B1,T1,d1=true,A1');
        Observer.Expect('d_ascending', 'B1,T1,d1=true,A1,B2,T2,d2=true,A2,B3,T3,d3=true,A3');
        Observer.Expect('A_descending', 'B3,T3,d3,A3=true,B2,T2,d2,A2=true,B1,T1,d1,A1=true');
        Observer.Expect('A_ascending', 'B1,T1,d1,A1=true,B2,T2,d2,A2=true,B3,T3,d3,A3=true');
        Observer.Expect('d_false_descending', 'B3,d3=true,A3,B2,d2=true,A2,B1,d1=true,A1');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure RowCodeReads_WebhookFilteredIsEmpty_Order()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveReads('webhook filtered isempty', Observer);
        Observer.Expect('B_descending', 'B3=true,T3,d3,A3,B2=true,T2,d2,A2,B1=true,T1,d1,A1');
        Observer.Expect('B_ascending', 'B1=true,T1,d1,A1,B2=true,T2,d2,A2,B3=true,T3,d3,A3');
        Observer.Expect('T_descending', 'B3,T3=true,d3,A3,B2,T2=true,d2,A2,B1,T1=true,d1,A1');
        Observer.Expect('T_ascending', 'B1,T1=true,d1,A1,B2,T2=true,d2,A2,B3,T3=true,d3,A3');
        Observer.Expect('d_descending', 'B3,T3,d3=true,A3,B2,T2,d2=true,A2,B1,T1,d1=true,A1');
        Observer.Expect('d_ascending', 'B1,T1,d1=true,A1,B2,T2,d2=true,A2,B3,T3,d3=true,A3');
        Observer.Expect('A_descending', 'B3,T3,d3,A3=true,B2,T2,d2,A2=true,B1,T1,d1,A1=true');
        Observer.Expect('A_ascending', 'B1,T1,d1,A1=true,B2,T2,d2,A2=true,B3,T3,d3,A3=true');
        Observer.Expect('d_false_descending', 'B3,d3=true,A3,B2,d2=true,A2,B1,d1=true,A1');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure RowCodeReads_WebhookCount_Order()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveReads('webhook count', Observer);
        Observer.Expect('B_descending', 'B3=0,T3,d3,A3,B2=0,T2,d2,A2,B1=0,T1,d1,A1');
        Observer.Expect('B_ascending', 'B1=0,T1,d1,A1,B2=0,T2,d2,A2,B3=0,T3,d3,A3');
        Observer.Expect('T_descending', 'B3,T3=0,d3,A3,B2,T2=0,d2,A2,B1,T1=0,d1,A1');
        Observer.Expect('T_ascending', 'B1,T1=0,d1,A1,B2,T2=0,d2,A2,B3,T3=0,d3,A3');
        Observer.Expect('d_descending', 'B3,T3,d3=0,A3,B2,T2,d2=0,A2,B1,T1,d1=0,A1');
        Observer.Expect('d_ascending', 'B1,T1,d1=0,A1,B2,T2,d2=0,A2,B3,T3,d3=0,A3');
        Observer.Expect('A_descending', 'B3,T3,d3,A3=0,B2,T2,d2,A2=0,B1,T1,d1,A1=0');
        Observer.Expect('A_ascending', 'B1,T1,d1,A1=0,B2,T2,d2,A2=0,B3,T3,d3,A3=0');
        Observer.Expect('d_false_descending', 'B3,d3=0,A3,B2,d2=0,A2,B1,d1=0,A1');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure RowCodeReads_WebhookFindSet_Order()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveReads('webhook findset', Observer);
        Observer.Expect('B_descending', 'B3=false,T3,d3,A3,B2=false,T2,d2,A2,B1=false,T1,d1,A1');
        Observer.Expect('B_ascending', 'B1=false,T1,d1,A1,B2=false,T2,d2,A2,B3=false,T3,d3,A3');
        Observer.Expect('T_descending', 'B3,T3=false,d3,A3,B2,T2=false,d2,A2,B1,T1=false,d1,A1');
        Observer.Expect('T_ascending', 'B1,T1=false,d1,A1,B2,T2=false,d2,A2,B3,T3=false,d3,A3');
        Observer.Expect('d_descending', 'B3,T3,d3=false,A3,B2,T2,d2=false,A2,B1,T1,d1=false,A1');
        Observer.Expect('d_ascending', 'B1,T1,d1=false,A1,B2,T2,d2=false,A2,B3,T3,d3=false,A3');
        Observer.Expect('A_descending', 'B3,T3,d3,A3=false,B2,T2,d2,A2=false,B1,T1,d1,A1=false');
        Observer.Expect('A_ascending', 'B1,T1,d1,A1=false,B2,T2,d2,A2=false,B3,T3,d3,A3=false');
        Observer.Expect('d_false_descending', 'B3,d3=false,A3,B2,d2=false,A2,B1,d1=false,A1');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;

    [Test]
    procedure RowCodeReads_WebhookRecordRefIsEmpty_Order()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveReads('webhook recordref isempty', Observer);
        Observer.Expect('B_descending', 'B3=true,T3,d3,A3,B2=true,T2,d2,A2,B1=true,T1,d1,A1');
        Observer.Expect('B_ascending', 'B1=true,T1,d1,A1,B2=true,T2,d2,A2,B3=true,T3,d3,A3');
        Observer.Expect('T_descending', 'B3,T3=true,d3,A3,B2,T2=true,d2,A2,B1,T1=true,d1,A1');
        Observer.Expect('T_ascending', 'B1,T1=true,d1,A1,B2,T2=true,d2,A2,B3,T3=true,d3,A3');
        Observer.Expect('d_descending', 'B3,T3,d3=true,A3,B2,T2,d2=true,A2,B1,T1,d1=true,A1');
        Observer.Expect('d_ascending', 'B1,T1,d1=true,A1,B2,T2,d2=true,A2,B3,T3,d3=true,A3');
        Observer.Expect('A_descending', 'B3,T3,d3,A3=true,B2,T2,d2,A2=true,B1,T1,d1,A1=true');
        Observer.Expect('A_ascending', 'B1,T1,d1,A1=true,B2,T2,d2,A2=true,B3,T3,d3,A3=true');
        Observer.Expect('d_false_descending', 'B3,d3=true,A3,B2,d2=true,A2,B1,d1=true,A1');
        Observer.Expect('left', '0');
        Observer.Verify();
    end;
}
