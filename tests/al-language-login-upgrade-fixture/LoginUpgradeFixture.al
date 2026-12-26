// Fixture app of the login Upgrade Tags and SingleInstance holder probe (al-runner issues 10428, 10624; corpus tests/al-language-login-upgrade-tags).
// Role: a dependency app of another publisher than Microsoft. Its OnAfterLogin subscriber (LUT Login) sets Upgrade Tags through the
//   System Application's Upgrade Tag codeunit and fills a SingleInstance holder (LUT Holder) that holds a SecretText and an HttpClient next to
//   a Boolean and a Text. LUT Tags registers a per-company and a per-database tag for SetAllUpgradeTags.
// Published only by the CI job test-login-upgrade-tags: its login writes Upgrade Tags rows that stay in the database and fills the holder of
//   every session of that job, so no other job may publish it.
// singleinstance-shared-on-purpose: the subject is the state the login leaves for every test codeunit of the session; the tests only read it
//   (tests/al-language-login-upgrade-tags changes the holder in one test, in the order the codeunit declares them).
codeunit 98150 "LUT Tags"
{
    procedure TagSet(): Code[250]
    begin
        exit('LUT-UT-SET');
    end;

    procedure TagAbsent(): Code[250]
    begin
        exit('LUT-UT-ABSENT');
    end;

    procedure TagReg(): Code[250]
    begin
        exit('LUT-UT-REG');
    end;

    procedure TagLate(): Code[250]
    begin
        exit('LUT-UT-LATE');
    end;

    procedure TagDbLate(): Code[250]
    begin
        exit('LUT-UT-DB-LATE');
    end;

    procedure TagDb(): Code[250]
    begin
        exit('LUT-UT-DB');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Upgrade Tag", OnGetPerCompanyUpgradeTags, '', false, false)]
    local procedure AddCompanyTags(var PerCompanyUpgradeTags: List of [Code[250]])
    begin
        PerCompanyUpgradeTags.Add(TagReg());
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Upgrade Tag", OnGetPerDatabaseUpgradeTags, '', false, false)]
    local procedure AddDatabaseTags(var PerDatabaseUpgradeTags: List of [Code[250]])
    begin
        PerDatabaseUpgradeTags.Add(TagDb());
        if not NavApp.IsInstalling() then
            PerDatabaseUpgradeTags.Add(TagDbLate());
    end;
}

codeunit 98151 "LUT Log"
{
    SingleInstance = true;

    var
        LoginCalls: Integer;
        HadSetBefore: Boolean;
        HasSetAfter: Boolean;
        HasAbsent: Boolean;
        Installing: Boolean;

    procedure RememberInstalling(NewInstalling: Boolean)
    begin
        Installing := NewInstalling;
    end;

    procedure LoginWasInstalling(): Boolean
    begin
        exit(Installing);
    end;

    procedure Called()
    begin
        LoginCalls += 1;
    end;

    procedure Calls(): Integer
    begin
        exit(LoginCalls);
    end;

    procedure Remember(NewHadSetBefore: Boolean; NewHasSetAfter: Boolean; NewHasAbsent: Boolean)
    begin
        HadSetBefore := NewHadSetBefore;
        HasSetAfter := NewHasSetAfter;
        HasAbsent := NewHasAbsent;
    end;

    procedure LoginSawSetBefore(): Boolean
    begin
        exit(HadSetBefore);
    end;

    procedure LoginSawSetAfter(): Boolean
    begin
        exit(HasSetAfter);
    end;

    procedure LoginSawAbsent(): Boolean
    begin
        exit(HasAbsent);
    end;
}

// The holder: what NPR License Mgt. has (a SecretText and an HttpClient next to flags and a text).
codeunit 98152 "LUT Holder"
{
    SingleInstance = true;

    var
        Flag: Boolean;
        Name: Text;
        Secret: SecretText;
        Secret2: SecretText;
        Client: HttpClient;
        Client2: HttpClient;
        ClientReady: Boolean;

    local procedure Sec(Value: Text) Result: SecretText
    begin
        Result := Value;
    end;

    procedure LoginFill()
    begin
        Flag := true;
        Name := 'from login';
        Secret := Sec('login secret');
        Client.DefaultRequestHeaders().Add('X-LUT-Login', 'one');
        ClientReady := true;
    end;

    procedure GetFlag(): Boolean
    begin
        exit(Flag);
    end;

    procedure GetName(): Text
    begin
        exit(Name);
    end;

    procedure SecretIsEmpty(): Boolean
    begin
        exit(Secret.IsEmpty());
    end;

    procedure Secret2IsEmpty(): Boolean
    begin
        exit(Secret2.IsEmpty());
    end;

    procedure ClientHasLoginHeader(): Boolean
    begin
        exit(Client.DefaultRequestHeaders().Contains('X-LUT-Login'));
    end;

    procedure Client2HasHeader(HeaderName: Text): Boolean
    begin
        exit(Client2.DefaultRequestHeaders().Contains(HeaderName));
    end;

    procedure GetClientReady(): Boolean
    begin
        exit(ClientReady);
    end;

    procedure ClientHeaderValue(): Text
    var
        Values: List of [Text];
    begin
        Client.DefaultRequestHeaders().GetValues('X-LUT-Login', Values);
        if Values.Count() = 0 then
            exit('none');
        exit(Values.Get(1));
    end;

    procedure TestSets()
    begin
        Secret2 := Sec('test secret');
        Client2.DefaultRequestHeaders().Add('X-LUT-Test', 'two');
    end;

    procedure TestFlips()
    begin
        Flag := false;
        Name := 'from test';
    end;
}

codeunit 98153 "LUT Login"
{
    var
        Tags: Codeunit "LUT Tags";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", OnAfterLogin, '', false, false)]
    local procedure OnLogin()
    var
        UpgradeTag: Codeunit "Upgrade Tag";
        Log: Codeunit "LUT Log";
        Holder: Codeunit "LUT Holder";
        Before: Boolean;
    begin
        Log.Called();
        Before := UpgradeTag.HasUpgradeTag(Tags.TagSet());
        if not Before then
            UpgradeTag.SetUpgradeTag(Tags.TagSet());
        UpgradeTag.SetAllUpgradeTags();
        Log.Remember(Before, UpgradeTag.HasUpgradeTag(Tags.TagSet()), UpgradeTag.HasUpgradeTag(Tags.TagAbsent()));
        Holder.LoginFill();
        // Only the session that is not an install session: what a login of the test session itself leaves.
        if not NavApp.IsInstalling() then
            if not UpgradeTag.HasUpgradeTag(Tags.TagLate()) then
                UpgradeTag.SetUpgradeTag(Tags.TagLate());
        Log.RememberInstalling(NavApp.IsInstalling());
    end;
}
