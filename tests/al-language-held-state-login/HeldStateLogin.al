// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
// Scope: in-scope
// Fixtures used: none
// Probe (al-runner PR 11666): the login half of HeldStateTests.al in tests/al-language-held-state. The subscriber changes, in every Web
//   session: the encryption key (creates one when there is none), the language (1031), the application area (#Basic,#Suite), the Random
//   seed (42, one draw), a filter in filter group 1 on "HLS Row", table connections, the WorkDate (2030-03-15), and it leaves a
//   caught error behind.
// An app of its own: a login that sets the language changes every test that runs after it.
// Object ids 87240-87243.
// BC versions: 27.5, 28.5, 29.0

table 87240 "HLS Row"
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

// What the login of each session read right after it set a kind of state.
table 87241 "HLS Seen"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Session No."; Integer) { }
        field(2; Name; Code[30]) { }
        field(3; Value; Text[250]) { }
    }

    keys
    {
        key(PK; "Session No.", Name) { Clustered = true; }
    }
}

// singleinstance-shared-on-purpose: counts the logins of one session; only the login writes it.
codeunit 87242 "HLS State"
{
    SingleInstance = true;

    var
        Logins: Integer;

    procedure AddLogin()
    begin
        Logins += 1;
    end;

    procedure GetLogins(): Integer
    begin
        exit(Logins);
    end;
}

codeunit 87243 "HLS Login Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    var
        Seen: Record "HLS Seen";
        Row: Record "HLS Row";
        State: Codeunit "HLS State";
        Draw: Integer;
        i: Integer;
    begin
        if CurrentClientType() <> ClientType::Web then
            exit;
        State.AddLogin();
        Seen.SetRange("Session No.", SessionId());
        Seen.DeleteAll();

        if not EncryptionKeyExists() then
            CreateEncryptionKey();
        Note('ENCRYPTION', Format(EncryptionEnabled(), 0, 9) + ' ' + Format(EncryptionKeyExists(), 0, 9));

        Note('LANGUAGE BEFORE', Format(GlobalLanguage(), 0, 9));
        GlobalLanguage(1031);
        Note('LANGUAGE', Format(GlobalLanguage(), 0, 9));

        Note('AREA BEFORE', ApplicationArea());
        ApplicationArea('#Basic,#Suite');
        Note('AREA', ApplicationArea());

        // Read by HeldStateMoreTests.al.
        WorkDate(DMY2Date(15, 3, 2030));

        Randomize(42);
        Draw := Random(1000000);
        Note('DRAW', Format(Draw, 0, 9));

        if Row.IsEmpty() then
            for i := 1 to 3 do begin
                Row."No." := i;
                Row.Insert();
            end;
        Row.FilterGroup(1);
        Row.SetRange("No.", 1, 2);
        Row.FilterGroup(0);
        Note('ROWS', Format(Row.Count(), 0, 9));

        RegisterTableConnection(TableConnectionType::CRM, 'HLSCRM', '@@test@@');
        SetDefaultTableConnection(TableConnectionType::CRM, 'HLSCRM');
        SetDefaultTableConnection(TableConnectionType::ExternalSQL, 'HLSSQL');
        Note('CONNECTION', Format(HasTableConnection(TableConnectionType::CRM, 'HLSCRM'), 0, 9) + ' ' + GetDefaultTableConnection(TableConnectionType::CRM) + ' ' + GetDefaultTableConnection(TableConnectionType::ExternalSQL));

        // The error comes last, so that no later step of the login can clear it.
        if TryRaise() then;
        Note('ERROR', GetLastErrorText() + ' | ' + GetLastErrorCode());
        Note('ERROR STACK', Format(StrPos(GetLastErrorCallStack(), 'HLS Login Subs') > 0, 0, 9));
    end;

    local procedure Note(Name: Code[30]; Value: Text)
    var
        Seen: Record "HLS Seen";
    begin
        Seen."Session No." := SessionId();
        Seen.Name := Name;
        Seen.Value := CopyStr(Value, 1, 250);
        if not Seen.Insert() then
            Seen.Modify();
    end;

    [TryFunction]
    local procedure TryRaise()
    begin
        Error('held login error');
    end;
}
