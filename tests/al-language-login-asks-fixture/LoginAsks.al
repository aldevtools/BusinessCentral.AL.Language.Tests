// Fixture app of the setup-ask probe of the first login (al-runner issue 10624; tests: tests/al-language-login-asks). It plays
//   the part of a dependency app: it subscribes to "Global Triggers".GetDatabaseTableTriggerSetup, and inside the asks for
//   "User Personalization" (2000000073) and "Job Queue Entry" (472) it inserts a row, sets the work date, writes a
//   SingleInstance codeunit and binds a manual subscriber, once each. It also subscribes to OnCompanyOpen,
//   OnCompanyOpenCompleted and OnAfterLogin and notes the order of all calls, with the work date at each call.
// Published only by the CI job test-login-asks: the asks are those of a database on which no one logged in yet, and the
//   subscribers here change what BC asks, so no other app with such a subscriber and no other test app may be in that job.

table 98320 "LAE Inserted A"
{
    DataClassification = SystemMetadata;

    fields { field(1; "No."; Integer) { } }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 98321 "LAE Inserted B"
{
    DataClassification = SystemMetadata;

    fields { field(1; "No."; Integer) { } }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 98322 "LAE Company Open"
{
    DataClassification = SystemMetadata;

    fields { field(1; "No."; Integer) { } }

    keys { key(PK; "No.") { Clustered = true; } }
}

table 98323 "LAE Open Completed"
{
    DataClassification = SystemMetadata;

    fields { field(1; "No."; Integer) { } }

    keys { key(PK; "No.") { Clustered = true; } }
}

// Only the test writes this table.
table 98324 "LAE Written Late"
{
    DataClassification = SystemMetadata;

    fields { field(1; "No."; Integer) { } }

    keys { key(PK; "No.") { Clustered = true; } }
}

permissionset 98320 "LAE All"
{
    Assignable = true;
    Permissions = tabledata "LAE Inserted A" = RIMD, tabledata "LAE Inserted B" = RIMD, tabledata "LAE Company Open" = RIMD,
        tabledata "LAE Open Completed" = RIMD, tabledata "LAE Written Late" = RIMD;
}

// singleinstance-shared-on-purpose: the probe is what the asks leave for the session.
codeunit 98320 "LAE Log"
{
    SingleInstance = true;

    var
        Tags: List of [Text];
        WorkDates: List of [Date];
        Seen: List of [Integer];

    procedure Add(Tag: Text)
    begin
        Tags.Add(Tag);
        WorkDates.Add(WorkDate());
    end;

    // Position of the first call with this tag, 0 when there was none.
    procedure Position(Tag: Text): Integer
    begin
        exit(Tags.IndexOf(Tag));
    end;

    procedure Count(Tag: Text) Result: Integer
    var
        Each: Text;
    begin
        foreach Each in Tags do
            if Each = Tag then
                Result += 1;
    end;

    procedure WorkDateAt(Tag: Text): Date
    begin
        exit(WorkDates.Get(Tags.IndexOf(Tag)));
    end;

    // The tables BC asked about before the first call with tag EndTag, in order, without the tables of this app.
    procedure AsksBefore(EndTag: Text) Result: Text
    var
        Tag: Text;
    begin
        foreach Tag in Tags do begin
            if Tag = EndTag then
                exit;
            if Tag.StartsWith('ask ') and not Tag.StartsWith('ask 983') then begin
                if Result <> '' then
                    Result += ',';
                Result += Tag.Substring(5);
            end;
        end;
    end;

    // true once per table id: the writes inside an ask run one time
    procedure First(TableId: Integer): Boolean
    begin
        if Seen.Contains(TableId) then
            exit(false);
        Seen.Add(TableId);
        exit(true);
    end;
}

// singleinstance-shared-on-purpose: the probe is what a write inside an ask leaves for the session.
codeunit 98321 "LAE Written"
{
    SingleInstance = true;

    var
        Value: Text;

    procedure Append(NewValue: Text)
    begin
        Value += NewValue;
    end;

    procedure Get(): Text
    begin
        exit(Value);
    end;
}

codeunit 98322 "LAE Bound"
{
    EventSubscriberInstance = Manual;

    var
        Name: Text;

    procedure SetName(NewName: Text)
    begin
        Name := NewName;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer)
    var
        Log: Codeunit "LAE Log";
    begin
        Log.Add('bound ' + Name + ' ' + Format(TableId, 0, 9));
    end;
}

// singleinstance-shared-on-purpose: it keeps the bound instances alive for the session.
codeunit 98323 "LAE Binder"
{
    SingleInstance = true;

    var
        BoundA: Codeunit "LAE Bound";
        BoundB: Codeunit "LAE Bound";

    procedure BindA(): Boolean
    begin
        BoundA.SetName('A');
        exit(BindSubscription(BoundA));
    end;

    procedure BindB(): Boolean
    begin
        BoundB.SetName('B');
        exit(BindSubscription(BoundB));
    end;
}

codeunit 98324 "LAE Subscribers"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer)
    var
        Log: Codeunit "LAE Log";
        Written: Codeunit "LAE Written";
        Binder: Codeunit "LAE Binder";
        A: Record "LAE Inserted A";
        B: Record "LAE Inserted B";
    begin
        Log.Add('ask ' + Format(TableId, 0, 9));
        if not (TableId in [2000000073, 472]) then
            exit;
        if not Log.First(TableId) then
            exit;
        if TableId = 2000000073 then begin
            A."No." := 1;
            Log.Add('inA-insert=' + Format(A.Insert(), 0, 9));
            WorkDate(20200101D);
            Written.Append('A');
            Log.Add('inA-bind=' + Format(Binder.BindA(), 0, 9));
            Log.Add('inA-end');
        end else begin
            B."No." := 1;
            Log.Add('inB-insert=' + Format(B.Insert(), 0, 9));
            WorkDate(20200202D);
            Written.Append('B');
            Log.Add('inB-bind=' + Format(Binder.BindB(), 0, 9));
            Log.Add('inB-end');
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure OnOpen()
    var
        Log: Codeunit "LAE Log";
        CompanyOpen: Record "LAE Company Open";
    begin
        Log.Add('open-begin');
        CompanyOpen."No." := 1;
        if CompanyOpen.Insert() then;
        WorkDate(20210303D);
        Log.Add('open-end');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure OnOpenCompleted()
    var
        Log: Codeunit "LAE Log";
        OpenCompleted: Record "LAE Open Completed";
    begin
        Log.Add('done-begin');
        OpenCompleted."No." := 1;
        if OpenCompleted.Insert() then;
        WorkDate(20220404D);
        Log.Add('done-end');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    var
        Log: Codeunit "LAE Log";
    begin
        Log.Add('login');
    end;
}
