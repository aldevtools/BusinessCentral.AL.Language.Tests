// Fixture app of the login and setup-ask probe (al-runner issue 9977, corpus tests/al-language-login-session).
// Role: setup-ask-only app without a login subscriber; its subscriber fails the ask of its own table ML F Boom.
// Published only by the CI job test-login-session: its login and setup-ask subscribers change every session of that job (rows
//   keyed by session, WorkDate, IsolatedStorage), so no other job may publish it.
// singleinstance-shared-on-purpose: the subject is the state the login and setup-ask subscribers leave for every test codeunit of
//   the session; the read codeunits of tests/al-language-login-session only read it and ML T Change, which runs last, changes it.
// Generated from the standalone probe (one SingleInstance holder per cell); each Dump() prints the holder's state as key=value pairs.
table 80914 "ML F AskTmp"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

// Ask-only: changed by the setup ask only, never by a login subscriber.
codeunit 80915 "ML F AskOnly"
{
    SingleInstance = true;

    var
        Asks: Integer;
        NoCompany: Integer;
        Seen: Dictionary of [Integer, Text];
        Lst: List of [Integer];
        RVs: List of [BigInteger];
        TmpRec: Record "ML F AskTmp" temporary;

    procedure Ask(TableId: Integer; Ph: Text)
    begin
        Asks += 1;
        if CompanyName() = '' then
            NoCompany += 1;
        if not Seen.ContainsKey(TableId) then
            Seen.Add(TableId, Ph);
        Lst.Add(TableId);
        RVs.Add(Database.LastUsedRowVersion());
        if not TmpRec.Get(1) then begin
            TmpRec.Init();
            TmpRec."No." := 1;
            TmpRec.Insert();
        end;
    end;

    procedure FirstRV(): BigInteger
    begin
        if RVs.Count() = 0 then
            exit(0);
        exit(RVs.Get(1));
    end;

    procedure LastRV(): BigInteger
    begin
        if RVs.Count() = 0 then
            exit(0);
        exit(RVs.Get(RVs.Count()));
    end;

    procedure Dump(): Text
    var
        K: Integer;
        Keys: Text;
        First: Text;
    begin
        foreach K in Seen.Keys() do begin
            if Keys <> '' then
                Keys += ',';
            Keys += Format(K) + ':' + Seen.Get(K);
        end;
        if Lst.Count() > 0 then
            First := Format(Lst.Get(1));
        exit('asks=' + Format(Asks) + ';noCompany=' + Format(NoCompany) + ';first=' + First + ';tables=' + Format(Seen.Count()) + '[' + Keys + ']' + ';tmp=' + Format(TmpRec.Count()));
    end;
}

codeunit 80916 "ML F Asks"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Global Triggers", 'GetDatabaseTableTriggerSetup', '', false, false)]
    local procedure OnAsk(TableId: Integer; var OnDatabaseInsert: Boolean; var OnDatabaseModify: Boolean; var OnDatabaseDelete: Boolean; var OnDatabaseRename: Boolean)
    var
        AskOnly: Codeunit "ML F AskOnly";
    begin
        AskOnly.Ask(TableId, 'f');
        if TableId = Database::"ML F Boom" then
            Error('ML F ask failed for ML F Boom');
    end;
}

table 80917 "ML F Boom"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}
