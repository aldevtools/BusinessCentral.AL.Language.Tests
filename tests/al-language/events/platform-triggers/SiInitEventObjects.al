// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Fixtures for SiInitEventTests.al (al-runner issue 9910): subscribers of "System Initialization".OnAfterInitialization in the test session.
// "LT IE9 Static Subs" notes every call of OnAfterInitialization, OnAfterLogin ("System Initialization") and OnCompanyOpen,
//   OnCompanyOpenCompleted ("Company Triggers") in the SingleInstance "LT IE9 Log", with the execution context, the value of
//   "System Initialization".IsInProgress() and whether a company is open. "LT IE9 Static Subs Skip" subscribes with
//   SkipOnMissingLicense and SkipOnMissingPermission true and only counts. "LT IE9 SI Counter" is the shape of the issue (a
//   SingleInstance codeunit that counts its own calls). "LT IE9 Manual Subs" and "LT IE9 Manual SI Subs" have
//   EventSubscriberInstance = Manual (the second one SingleInstance too); the tests bind them.
// BC versions: 27 - 29
// singleinstance-shared-on-purpose: every test codeunit of SiInitEventTests.al reads the login state of the one test session; that is the probe.

codeunit 76760 "LT IE9 Log"
{
    SingleInstance = true;

    var
        Calls: Text;
        SkipFlags: Integer;

    procedure AddSkipFlags()
    begin
        SkipFlags += 1;
    end;

    procedure SkipFlagsCount(): Integer
    begin
        exit(SkipFlags);
    end;

    procedure Add(Name: Text)
    begin
        Calls += Name + ';';
    end;

    procedure AsText(): Text
    begin
        exit(Calls);
    end;

    procedure CountOf(Name: Text): Integer
    var
        Part: Text;
        N: Integer;
    begin
        foreach Part in Calls.Split(';') do
            if Part.StartsWith(Name + '[') or (Part = Name) then
                N += 1;
        exit(N);
    end;
}

codeunit 76761 "LT IE9 Static Subs"
{
    var
        Log: Codeunit "LT IE9 Log";

    local procedure Facts(): Text
    var
        SysInit: Codeunit "System Initialization";
    begin
        exit('[ctx=' + Format(Session.GetExecutionContext()) + ',prog=' + Format(SysInit.IsInProgress()) + ',company=' + Format(CompanyName() <> '') + ']');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure AfterInitialization()
    begin
        Log.Add('Init' + Facts());
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure AfterLogin()
    begin
        Log.Add('Login' + Facts());
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure CompanyOpen()
    begin
        Log.Add('CompanyOpen' + Facts());
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CompanyOpenCompleted()
    begin
        Log.Add('CompanyOpenCompleted' + Facts());
    end;
}

codeunit 76762 "LT IE9 Static Subs Skip"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', true, true)]
    local procedure AfterInitializationSkip()
    var
        Log: Codeunit "LT IE9 Log";
    begin
        Log.AddSkipFlags();
    end;
}

codeunit 76763 "LT IE9 SI Counter"
{
    SingleInstance = true;

    var
        Raised: Integer;

    procedure Count(): Integer
    begin
        exit(Raised);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure OnAfterInitialization()
    begin
        Raised += 1;
    end;
}

codeunit 76764 "LT IE9 Manual Subs"
{
    EventSubscriberInstance = Manual;

    var
        Raised: Integer;

    procedure Count(): Integer
    begin
        exit(Raised);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure ManualInit()
    var
        Log: Codeunit "LT IE9 Log";
    begin
        Raised += 1;
        Log.Add('ManualInit');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure ManualLogin()
    var
        Log: Codeunit "LT IE9 Log";
    begin
        Raised += 1;
        Log.Add('ManualLogin');
    end;
}

codeunit 76765 "LT IE9 Manual SI Subs"
{
    EventSubscriberInstance = Manual;
    SingleInstance = true;

    var
        Raised: Integer;

    procedure Count(): Integer
    begin
        exit(Raised);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure ManualSiInit()
    var
        Log: Codeunit "LT IE9 Log";
    begin
        Raised += 1;
        Log.Add('ManualSiInit');
    end;
}

