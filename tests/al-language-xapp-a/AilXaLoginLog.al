// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoincrement-property
// Scope: in-scope
// Probe (al-runner PR 9797; tests: tests/al-language/record/AutoIncrementAfterLogin.al): a dependency app's
//   "System Initialization".OnAfterLogin subscriber appends one row to a table with an AutoIncrement key, as a change log that a
//   partner login turns on does. The tests of the corpus app then append to the same table and read the key.
//   - "LT AIL XA Log" (Integer key) and "LT AIL XA Big Log" (BigInteger key): the login appends one row to each.
//   - "LT AIL XA Watched": its OnAfterInsertEvent subscriber appends one row to "LT AIL XA Log" with Insert(true), as a change log
//     does from the database events.
//   - "LT AIL XA Memo" keeps the keys the login and the event subscriber took, the number of logins in the session, and the last
//     key a test took.
//   The login runs in every session of the corpus run: the subscriber never fails. It writes only when GuiAllowed() is true (the
//   test session; not background sessions), and only into its own tables.
// BC versions: 27 - 29

table 99910 "LT AIL XA Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 99911 "LT AIL XA Big Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; BigInteger) { AutoIncrement = true; }
        field(2; Note; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 99912 "LT AIL XA Watched"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K; Code[20]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: the subject is the counter of the login's table across the test codeunits of the one session
// the test runner uses; the memo is the session's record of the keys the login and the tests took, and every test reads it
// relative to a key it noted.
codeunit 99913 "LT AIL XA Memo"
{
    SingleInstance = true;

    var
        LoginKey: Integer;
        LoginBigKey: BigInteger;
        LoginCalls: Integer;
        EventKey: Integer;
        LastTestKey: Integer;

    procedure SetLogin(K: Integer; BigK: BigInteger)
    begin
        LoginKey := K;
        LoginBigKey := BigK;
        LoginCalls += 1;
    end;

    procedure SetEvent(K: Integer)
    begin
        EventKey := K;
    end;

    procedure SetLastTestKey(K: Integer)
    begin
        LastTestKey := K;
    end;

    procedure GetLoginKey(): Integer
    begin
        exit(LoginKey);
    end;

    procedure GetLoginBigKey(): BigInteger
    begin
        exit(LoginBigKey);
    end;

    procedure GetLoginCalls(): Integer
    begin
        exit(LoginCalls);
    end;

    procedure GetEventKey(): Integer
    begin
        exit(EventKey);
    end;

    procedure GetLastTestKey(): Integer
    begin
        exit(LastTestKey);
    end;
}

codeunit 99914 "LT AIL XA Login Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    var
        L: Record "LT AIL XA Log";
        B: Record "LT AIL XA Big Log";
        Memo: Codeunit "LT AIL XA Memo";
    begin
        if not GuiAllowed() then
            exit;
        L.Note := 'login';
        L.Insert();
        B.Note := 'login';
        B.Insert();
        Memo.SetLogin(L."Entry No.", B."Entry No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT AIL XA Watched", 'OnAfterInsertEvent', '', false, false)]
    local procedure WatchedInserted(var Rec: Record "LT AIL XA Watched"; RunTrigger: Boolean)
    var
        L: Record "LT AIL XA Log";
        Memo: Codeunit "LT AIL XA Memo";
    begin
        if Rec.IsTemporary() then
            exit;
        L.Note := Rec.K;
        L.Insert(true);
        Memo.SetEvent(L."Entry No.");
    end;
}
