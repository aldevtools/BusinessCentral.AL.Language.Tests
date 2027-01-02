// Fixture of the login isolated storage cells (al-runner issue 12677; corpus tests/al-language-login-upgrade-tags,
//   LoginIsolatedStorageCellsTests.al).
// Role: the same dependency app as LoginIsolatedStorage.al. One OnAfterLogin subscriber writes a set of keys (prefix c-) in all four
//   DataScopes in every session that logs in: Set with a value that differs per session, Set with the same value, Delete, a key only
//   the first login writes, a key only a Web session writes, and a counter. A second subscriber copies one of them to a table row, a
//   SingleInstance global and another key.
// Published only by the CI job test-login-upgrade-tags.
codeunit 98190 "LUT Iso Cells Login"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", OnAfterLogin, '', false, false)]
    local procedure OnLogin()
    var
        Api: Codeunit "LUT Iso Api";
        Scope: Integer;
        Count: Integer;
        Value: Text;
    begin
        for Scope := 1 to 4 do begin
            Api.Write(Scope, 'c-over', Format(SessionId()));
            Api.Write(Scope, 'c-same', 'same');
            if Api.Remove(Scope, 'c-del') then;
            if Api.Read(Scope, 'c-once') = '-' then
                Api.Write(Scope, 'c-once', Format(SessionId()));
            if CurrentClientType() = ClientType::Web then
                Api.Write(Scope, 'c-web', 'web');
            Value := Api.Read(Scope, 'c-cnt');
            Count := 0;
            if Value <> '-' then
                Evaluate(Count, Value);
            Api.Write(Scope, 'c-cnt', Format(Count + 1));
        end;
        for Scope := 1 to 2 do begin
            Api.Write(Scope, 'c-pbtSame', 'v');
            Api.Write(Scope, 'c-pbtOther', 'v');
            Api.Write(Scope, 'c-pbtFree', 'v');
        end;
        Api.Write(1, 'c-copy', Format(SessionId()));
    end;
}

codeunit 98191 "LUT Iso Cells Copier"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", OnAfterLogin, '', false, false)]
    local procedure OnLogin()
    var
        Row: Record "LUT Iso Row";
        Api: Codeunit "LUT Iso Api";
        Mark: Codeunit "LUT Iso Cells Mark";
        Value: Text;
    begin
        Value := Api.Read(1, 'c-copy');
        Row."Code" := CopyStr('own' + Format(SessionId()), 1, MaxStrLen(Row."Code"));
        Row.Dump := CopyStr(Value, 1, MaxStrLen(Row.Dump));
        if not Row.Insert() then
            Row.Modify();
        Mark.Keep('own', Value);
        Api.Write(1, 'c-ownCopy', Value);
    end;
}

// singleinstance-shared-on-purpose: the login subscribers keep the value they copied; one test codeunit reads it.
codeunit 98192 "LUT Iso Cells Mark"
{
    SingleInstance = true;

    var
        Kept: Dictionary of [Text, Text];

    procedure Keep(Name: Text; Value: Text)
    begin
        Kept.Set(Name, Value);
    end;

    procedure Get(Name: Text): Text
    begin
        if Kept.ContainsKey(Name) then
            exit(Kept.Get(Name));
        exit('-');
    end;
}
