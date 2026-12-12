// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Fixtures: XApp B of the by-id codeunit probe: the publisher "LT SBC XB Publisher" (79951; IntegrationEvent, BusinessEvent, IntegrationEvent with
//   IncludeSender; every event has a var Text parameter the subscribers append their tag to) and the subscriber codeunits 79970 - 79975 (by id,
//   by name, both with skip flags true,true, a Manual one, a mixed one) of that publisher and of Format Address (365), System Initialization
//   (150) and Company Triggers (2000000003).
// Probe (al-runner issue 10531, follow-up of corpus pull request 2079): subscribers that name a Microsoft or dependency-app CODEUNIT by object
//   id ([EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', ...)]) next to subscribers that name it by name. Fixtures of the probe
//   tests/al-language/events/subscriber-by-id/SbiCodeunitTests.al: each subscriber codeunit notes its tag. Tags: X* = XApp A, D* = XApp B,
//   C* = XApp C, A* = the app under test; second letter I = by id, N = by name, SI / SN = by id / by name with SkipOnMissingLicense and
//   SkipOnMissingPermission true, A/B/M/Z = the methods of the "mixed" codeunits (declared Zulu, Alpha, Mike, Bravo; two by id, two by name);
//   AL / AH (third letter L / H) = app codeunit ids below (79952 - 79957) / above (79980, 79981) the dependency codeunits (79960 - 79978).
// Install code is not used here (check-install-triggers.py).
// BC versions: 27 - 29


codeunit 79951 "LT SBC XB Publisher"
{
    procedure Name(): Text
    begin
        exit('pub');
    end;

    procedure RaiseIntegration() Collected: Text
    begin
        OnIntegration(Collected);
    end;

    procedure RaiseBusiness() Collected: Text
    begin
        OnBusiness(Collected);
    end;

    procedure RaiseSender() Collected: Text
    begin
        OnSender(Collected);
    end;

    [IntegrationEvent(false, false)]
    procedure OnIntegration(var Collected: Text)
    begin
    end;

    [BusinessEvent(false)]
    procedure OnBusiness(var Collected: Text)
    begin
    end;

    [IntegrationEvent(true, false)]
    procedure OnSender(var Collected: Text)
    begin
    end;
}

codeunit 79970 "LT SBC XB Subs DI"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnIntegration', '', false, false)]
    local procedure OwnIntegration(var Collected: Text)
    begin
        Collected += 'DI;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnBusiness', '', false, false)]
    local procedure OwnBusiness(var Collected: Text)
    begin
        Collected += 'DI;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnSender', '', false, false)]
    local procedure OwnSender(Sender: Codeunit "LT SBC XB Publisher"; var Collected: Text)
    begin
        Collected += 'DI(' + Sender.Name() + ');';
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', false, false)]
    local procedure FmtBefore()
    begin
        Memo.Add('DI:before');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnFormatAddrOnAfterGetCountry', '', false, false)]
    local procedure FmtGetCountry(var AddrArray: array[8] of Text[100]; var IsHandled: Boolean)
    begin
        Memo.Add('DI:country');
        if Memo.HandleOn() then begin
            AddrArray[1] := AddrArray[1] + 'DI;';
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnAfterFormatAddress', '', false, false)]
    local procedure FmtAfter()
    begin
        Memo.Add('DI:after');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterInitialization', '', false, false)]
    local procedure SiInit()
    begin
        Memo.Login('init', 'DI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 2000000003, 'OnCompanyOpen', '', false, false)]
    local procedure CtOpen()
    begin
        Memo.Login('open', 'DI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', '', false, false)]
    local procedure SiLogin()
    begin
        Memo.Login('login', 'DI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 2000000003, 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CtCompleted()
    begin
        Memo.Login('completed', 'DI');
    end;

}

codeunit 79971 "LT SBC XB Subs DN"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnIntegration', '', false, false)]
    local procedure OwnIntegration(var Collected: Text)
    begin
        Collected += 'DN;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnBusiness', '', false, false)]
    local procedure OwnBusiness(var Collected: Text)
    begin
        Collected += 'DN;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnSender', '', false, false)]
    local procedure OwnSender(Sender: Codeunit "LT SBC XB Publisher"; var Collected: Text)
    begin
        Collected += 'DN(' + Sender.Name() + ');';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', false, false)]
    local procedure FmtBefore()
    begin
        Memo.Add('DN:before');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnFormatAddrOnAfterGetCountry', '', false, false)]
    local procedure FmtGetCountry(var AddrArray: array[8] of Text[100]; var IsHandled: Boolean)
    begin
        Memo.Add('DN:country');
        if Memo.HandleOn() then begin
            AddrArray[1] := AddrArray[1] + 'DN;';
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnAfterFormatAddress', '', false, false)]
    local procedure FmtAfter()
    begin
        Memo.Add('DN:after');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure SiInit()
    begin
        Memo.Login('init', 'DN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure CtOpen()
    begin
        Memo.Login('open', 'DN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure SiLogin()
    begin
        Memo.Login('login', 'DN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CtCompleted()
    begin
        Memo.Login('completed', 'DN');
    end;

}

codeunit 79972 "LT SBC XB Subs DSI"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnIntegration', '', true, true)]
    local procedure OwnIntegration(var Collected: Text)
    begin
        Collected += 'DSI;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnBusiness', '', true, true)]
    local procedure OwnBusiness(var Collected: Text)
    begin
        Collected += 'DSI;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnSender', '', true, true)]
    local procedure OwnSender(Sender: Codeunit "LT SBC XB Publisher"; var Collected: Text)
    begin
        Collected += 'DSI(' + Sender.Name() + ');';
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', true, true)]
    local procedure FmtBefore()
    begin
        Memo.Add('DSI:before');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnFormatAddrOnAfterGetCountry', '', true, true)]
    local procedure FmtGetCountry(var AddrArray: array[8] of Text[100]; var IsHandled: Boolean)
    begin
        Memo.Add('DSI:country');
        if Memo.HandleOn() then begin
            AddrArray[1] := AddrArray[1] + 'DSI;';
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnAfterFormatAddress', '', true, true)]
    local procedure FmtAfter()
    begin
        Memo.Add('DSI:after');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterInitialization', '', true, true)]
    local procedure SiInit()
    begin
        Memo.Login('init', 'DSI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 2000000003, 'OnCompanyOpen', '', true, true)]
    local procedure CtOpen()
    begin
        Memo.Login('open', 'DSI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', '', true, true)]
    local procedure SiLogin()
    begin
        Memo.Login('login', 'DSI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 2000000003, 'OnCompanyOpenCompleted', '', true, true)]
    local procedure CtCompleted()
    begin
        Memo.Login('completed', 'DSI');
    end;

}

codeunit 79973 "LT SBC XB Subs DSN"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnIntegration', '', true, true)]
    local procedure OwnIntegration(var Collected: Text)
    begin
        Collected += 'DSN;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnBusiness', '', true, true)]
    local procedure OwnBusiness(var Collected: Text)
    begin
        Collected += 'DSN;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnSender', '', true, true)]
    local procedure OwnSender(Sender: Codeunit "LT SBC XB Publisher"; var Collected: Text)
    begin
        Collected += 'DSN(' + Sender.Name() + ');';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', true, true)]
    local procedure FmtBefore()
    begin
        Memo.Add('DSN:before');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnFormatAddrOnAfterGetCountry', '', true, true)]
    local procedure FmtGetCountry(var AddrArray: array[8] of Text[100]; var IsHandled: Boolean)
    begin
        Memo.Add('DSN:country');
        if Memo.HandleOn() then begin
            AddrArray[1] := AddrArray[1] + 'DSN;';
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnAfterFormatAddress', '', true, true)]
    local procedure FmtAfter()
    begin
        Memo.Add('DSN:after');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', true, true)]
    local procedure SiInit()
    begin
        Memo.Login('init', 'DSN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', true, true)]
    local procedure CtOpen()
    begin
        Memo.Login('open', 'DSN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', true, true)]
    local procedure SiLogin()
    begin
        Memo.Login('login', 'DSN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', true, true)]
    local procedure CtCompleted()
    begin
        Memo.Login('completed', 'DSN');
    end;

}

codeunit 79974 "LT SBC XB Manual"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnIntegration', '', false, false)]
    local procedure ManualId(var Collected: Text)
    begin
        Collected += 'DMI;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnIntegration', '', false, false)]
    local procedure ManualName(var Collected: Text)
    begin
        Collected += 'DMN;';
    end;
}

codeunit 79975 "LT SBC XB Subs DMixed"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure Zulu()
    begin
        Memo.Login('login', 'DZ');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', '', false, false)]
    local procedure Alpha()
    begin
        Memo.Login('login', 'DA');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure Mike()
    begin
        Memo.Login('login', 'DM');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', '', false, false)]
    local procedure Bravo()
    begin
        Memo.Login('login', 'DB');
    end;
}
