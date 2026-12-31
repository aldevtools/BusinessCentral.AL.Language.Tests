// Fixture of the login isolated storage probe (al-runner issue 12677; corpus tests/al-language-login-upgrade-tags, LoginIsolatedStorageTests.al).
// Role: a dependency app of another publisher than Microsoft. Install code stores keys, two OnAfterLogin subscribers then change the
//   isolated storage of this app: a new key, a key over an install key, Delete of install keys, SetEncrypted, one key set by both
//   subscribers, a Set made by a helper codeunit, a Set after a record Insert, and one key in each of the other DataScopes. Isolated
//   storage belongs to one app, so tests reach it through codeunit "LUT Iso Api".
// Published only by the CI job test-login-upgrade-tags.
table 98150 "LUT Iso Row"
{
    DataClassification = SystemMetadata;
    InherentPermissions = RIMDX;

    fields
    {
        field(1; "Code"; Code[30]) { }
        field(2; Dump; Text[2048]) { }
        field(3; Iso; Text[2048]) { }
        field(4; Mine; Boolean) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

codeunit 98154 "LUT Iso Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    begin
        IsolatedStorage.Set('mOver', 'inst', DataScope::Module);
        IsolatedStorage.Set('mDel', 'inst', DataScope::Module);
        IsolatedStorage.Set('mKeep', 'inst', DataScope::Module);
        IsolatedStorage.Set('gone-F', 'inst', DataScope::Module);
        IsolatedStorage.Set('gone-C', 'inst', DataScope::Module);
        IsolatedStorage.Set('gone-D', 'inst', DataScope::Module);
    end;
}

codeunit 98155 "LUT Iso Login"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", OnAfterLogin, '', false, false)]
    local procedure OnLogin()
    var
        Row: Record "LUT Iso Row";
        Api: Codeunit "LUT Iso Api";
    begin
        IsolatedStorage.Set('sid', Format(SessionId()), DataScope::Module);
        IsolatedStorage.Set('mNew', 'vNew', DataScope::Module);
        IsolatedStorage.Set('mOver', 'login', DataScope::Module);
        if IsolatedStorage.Delete('mDel', DataScope::Module) then;
        if IsolatedStorage.Delete('gone-F', DataScope::Module) then;
        if IsolatedStorage.Delete('gone-C', DataScope::Module) then;
        if IsolatedStorage.Delete('gone-D', DataScope::Module) then;
        IsolatedStorage.Set('mEncOk', Format(IsolatedStorage.SetEncrypted('mEnc', 'vEnc', DataScope::Module)), DataScope::Module);
        IsolatedStorage.Set('mTwo', 'one', DataScope::Module);
        Api.NoteOrder('A');
        Api.HelperSet('mHelp', 'vHelp');
        Row."Code" := CopyStr('L' + Format(SessionId()), 1, MaxStrLen(Row."Code"));
        if Row.Insert() then;
        IsolatedStorage.Set('mIns', 'vIns', DataScope::Module);
        IsolatedStorage.Set('sCo', 'vCo', DataScope::Company);
        IsolatedStorage.Set('sUs', 'vUs', DataScope::User);
        IsolatedStorage.Set('sCU', 'vCU', DataScope::CompanyAndUser);
        IsolatedStorage.Set('chg-F', 'login', DataScope::Module);
        IsolatedStorage.Set('chg-C', 'login', DataScope::Module);
        IsolatedStorage.Set('chg-D', 'login', DataScope::Module);
        IsolatedStorage.Set('del-F', 'login', DataScope::Module);
        IsolatedStorage.Set('del-C', 'login', DataScope::Module);
        IsolatedStorage.Set('del-D', 'login', DataScope::Module);
    end;
}

codeunit 98156 "LUT Iso Login Second"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", OnAfterLogin, '', false, false)]
    local procedure OnLogin()
    var
        Api: Codeunit "LUT Iso Api";
    begin
        IsolatedStorage.Set('mTwo', 'two', DataScope::Module);
        Api.NoteOrder('B');
    end;
}

// singleinstance-shared-on-purpose: each mutating test codeunit notes itself, the reading codeunit that follows asks whether it runs in
//   the same session.
codeunit 98157 "LUT Iso Seen"
{
    SingleInstance = true;

    var
        Seen: List of [Text];

    procedure Mark(Name: Text)
    begin
        Seen.Add(Name);
    end;

    procedure Marked(Name: Text): Boolean
    begin
        exit(Seen.Contains(Name));
    end;
}

codeunit 98158 "LUT Iso Api"
{
    // Run by StartSession: what the background session reads, written to the row 'BG'.
    trigger OnRun()
    var
        Row: Record "LUT Iso Row";
    begin
        Row."Code" := 'BG';
        Row.Dump := CopyStr(Dump(), 1, MaxStrLen(Row.Dump));
        Row.Iso := CopyStr(DumpIso('D'), 1, MaxStrLen(Row.Iso));
        Row.Mine := SidIsMine();
        Row.Insert();
    end;

    procedure NoteOrder(Letter: Text)
    var
        Order: Text;
    begin
        if IsolatedStorage.Get('o-' + Format(SessionId()), DataScope::Module, Order) then;
        IsolatedStorage.Set('o-' + Format(SessionId()), Order + Letter, DataScope::Module);
    end;

    procedure HelperSet(KeyName: Text; Value: Text)
    begin
        IsolatedStorage.Set(KeyName, Value, DataScope::Module);
    end;

    local procedure State(KeyName: Text; Scope: DataScope): Text
    var
        Value: Text;
        Read: Text;
    begin
        Read := '-';
        if IsolatedStorage.Get(KeyName, Scope, Value) then
            Read := Value;
        exit(Format(IsolatedStorage.Contains(KeyName, Scope)) + ':' + Read);
    end;

    local procedure One(KeyName: Text; Scope: DataScope): Text
    begin
        exit(KeyName + '=' + State(KeyName, Scope) + ' ');
    end;

    // The keys the logins and the install code leave.
    procedure Dump(): Text
    var
        Order: Text;
    begin
        if not IsolatedStorage.Get('o-' + Format(SessionId()), DataScope::Module, Order) then
            Order := '-';
        exit(One('mNew', DataScope::Module) + One('mOver', DataScope::Module) + One('mDel', DataScope::Module) +
            One('mKeep', DataScope::Module) + One('mEnc', DataScope::Module) + One('mEncOk', DataScope::Module) +
            One('mTwo', DataScope::Module) + 'order=' + Order + ' ' + One('mHelp', DataScope::Module) +
            One('mIns', DataScope::Module) + One('sCo', DataScope::Company) + One('sUs', DataScope::User) +
            One('sCU', DataScope::CompanyAndUser));
    end;

    // The three keys one isolation level changes: set by the login, set by the login, deleted by the login.
    procedure DumpIso(Iso: Text): Text
    begin
        exit(One('chg-' + Iso, DataScope::Module) + One('del-' + Iso, DataScope::Module) + One('gone-' + Iso, DataScope::Module));
    end;

    procedure Mutate(Iso: Text): Text
    begin
        IsolatedStorage.Set('chg-' + Iso, 'test', DataScope::Module);
        IsolatedStorage.Set('gone-' + Iso, 'test', DataScope::Module);
        exit(Format(IsolatedStorage.Delete('del-' + Iso, DataScope::Module)));
    end;

    procedure DeleteKey(KeyName: Text): Boolean
    begin
        exit(IsolatedStorage.Delete(KeyName, DataScope::Module));
    end;

    procedure SidIsMine(): Boolean
    var
        Value: Text;
    begin
        if not IsolatedStorage.Get('sid', DataScope::Module, Value) then
            exit(false);
        exit(Value = Format(SessionId()));
    end;
}

// Reads the storage from a page background task.
codeunit 98159 "LUT Iso Worker"
{
    trigger OnRun()
    var
        Api: Codeunit "LUT Iso Api";
        Results: Dictionary of [Text, Text];
    begin
        Results.Add('dump', Api.Dump());
        Results.Add('iso', Api.DumpIso('D'));
        Results.Add('mine', Format(Api.SidIsMine()));
        Page.SetBackgroundTaskResult(Results);
    end;
}
