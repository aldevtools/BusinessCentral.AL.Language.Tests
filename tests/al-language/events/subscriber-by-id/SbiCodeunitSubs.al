// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Fixtures: the app under test of the by-id codeunit probe: subscriber codeunits 79952 - 79957 (below the ids of the dependency apps) and 79980,
//   79981 (above them) of the publisher of XApp B and of Format Address (365), System Initialization (150) and Company Triggers (2000000003).
// Probe (al-runner issue 10531, follow-up of corpus pull request 2079): subscribers that name a Microsoft or dependency-app CODEUNIT by object
//   id ([EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', ...)]) next to subscribers that name it by name. Fixtures of the probe
//   tests/al-language/events/subscriber-by-id/SbiCodeunitTests.al: each subscriber codeunit notes its tag. Tags: X* = XApp A, D* = XApp B,
//   C* = XApp C, A* = the app under test; second letter I = by id, N = by name, SI / SN = by id / by name with SkipOnMissingLicense and
//   SkipOnMissingPermission true, A/B/M/Z = the methods of the "mixed" codeunits (declared Zulu, Alpha, Mike, Bravo; two by id, two by name);
//   AL / AH (third letter L / H) = app codeunit ids below (79952 - 79957) / above (79980, 79981) the dependency codeunits (79960 - 79978).
// Install code is not used here (check-install-triggers.py).
// BC versions: 27 - 29


codeunit 79952 "LT SBC Subs AIL"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnIntegration', '', false, false)]
    local procedure OwnIntegration(var Collected: Text)
    begin
        Collected += 'AIL;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnBusiness', '', false, false)]
    local procedure OwnBusiness(var Collected: Text)
    begin
        Collected += 'AIL;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnSender', '', false, false)]
    local procedure OwnSender(Sender: Codeunit "LT SBC XB Publisher"; var Collected: Text)
    begin
        Collected += 'AIL(' + Sender.Name() + ');';
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', false, false)]
    local procedure FmtBefore()
    begin
        Memo.Add('AIL:before');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnFormatAddrOnAfterGetCountry', '', false, false)]
    local procedure FmtGetCountry(var AddrArray: array[8] of Text[100]; var IsHandled: Boolean)
    begin
        Memo.Add('AIL:country');
        if Memo.HandleOn() then begin
            AddrArray[1] := AddrArray[1] + 'AIL;';
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnAfterFormatAddress', '', false, false)]
    local procedure FmtAfter()
    begin
        Memo.Add('AIL:after');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterInitialization', '', false, false)]
    local procedure SiInit()
    begin
        Memo.Login('init', 'AIL');
    end;

    [EventSubscriber(ObjectType::Codeunit, 2000000003, 'OnCompanyOpen', '', false, false)]
    local procedure CtOpen()
    begin
        Memo.Login('open', 'AIL');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', '', false, false)]
    local procedure SiLogin()
    begin
        Memo.Login('login', 'AIL');
    end;

    [EventSubscriber(ObjectType::Codeunit, 2000000003, 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CtCompleted()
    begin
        Memo.Login('completed', 'AIL');
    end;

}

codeunit 79953 "LT SBC Subs ANL"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnIntegration', '', false, false)]
    local procedure OwnIntegration(var Collected: Text)
    begin
        Collected += 'ANL;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnBusiness', '', false, false)]
    local procedure OwnBusiness(var Collected: Text)
    begin
        Collected += 'ANL;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnSender', '', false, false)]
    local procedure OwnSender(Sender: Codeunit "LT SBC XB Publisher"; var Collected: Text)
    begin
        Collected += 'ANL(' + Sender.Name() + ');';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', false, false)]
    local procedure FmtBefore()
    begin
        Memo.Add('ANL:before');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnFormatAddrOnAfterGetCountry', '', false, false)]
    local procedure FmtGetCountry(var AddrArray: array[8] of Text[100]; var IsHandled: Boolean)
    begin
        Memo.Add('ANL:country');
        if Memo.HandleOn() then begin
            AddrArray[1] := AddrArray[1] + 'ANL;';
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnAfterFormatAddress', '', false, false)]
    local procedure FmtAfter()
    begin
        Memo.Add('ANL:after');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure SiInit()
    begin
        Memo.Login('init', 'ANL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure CtOpen()
    begin
        Memo.Login('open', 'ANL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure SiLogin()
    begin
        Memo.Login('login', 'ANL');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CtCompleted()
    begin
        Memo.Login('completed', 'ANL');
    end;

}

codeunit 79954 "LT SBC Subs ASI"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnIntegration', '', true, true)]
    local procedure OwnIntegration(var Collected: Text)
    begin
        Collected += 'ASI;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnBusiness', '', true, true)]
    local procedure OwnBusiness(var Collected: Text)
    begin
        Collected += 'ASI;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnSender', '', true, true)]
    local procedure OwnSender(Sender: Codeunit "LT SBC XB Publisher"; var Collected: Text)
    begin
        Collected += 'ASI(' + Sender.Name() + ');';
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', true, true)]
    local procedure FmtBefore()
    begin
        Memo.Add('ASI:before');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnFormatAddrOnAfterGetCountry', '', true, true)]
    local procedure FmtGetCountry(var AddrArray: array[8] of Text[100]; var IsHandled: Boolean)
    begin
        Memo.Add('ASI:country');
        if Memo.HandleOn() then begin
            AddrArray[1] := AddrArray[1] + 'ASI;';
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnAfterFormatAddress', '', true, true)]
    local procedure FmtAfter()
    begin
        Memo.Add('ASI:after');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterInitialization', '', true, true)]
    local procedure SiInit()
    begin
        Memo.Login('init', 'ASI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 2000000003, 'OnCompanyOpen', '', true, true)]
    local procedure CtOpen()
    begin
        Memo.Login('open', 'ASI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', '', true, true)]
    local procedure SiLogin()
    begin
        Memo.Login('login', 'ASI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 2000000003, 'OnCompanyOpenCompleted', '', true, true)]
    local procedure CtCompleted()
    begin
        Memo.Login('completed', 'ASI');
    end;

}

codeunit 79955 "LT SBC Subs ASN"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnIntegration', '', true, true)]
    local procedure OwnIntegration(var Collected: Text)
    begin
        Collected += 'ASN;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnBusiness', '', true, true)]
    local procedure OwnBusiness(var Collected: Text)
    begin
        Collected += 'ASN;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnSender', '', true, true)]
    local procedure OwnSender(Sender: Codeunit "LT SBC XB Publisher"; var Collected: Text)
    begin
        Collected += 'ASN(' + Sender.Name() + ');';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', true, true)]
    local procedure FmtBefore()
    begin
        Memo.Add('ASN:before');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnFormatAddrOnAfterGetCountry', '', true, true)]
    local procedure FmtGetCountry(var AddrArray: array[8] of Text[100]; var IsHandled: Boolean)
    begin
        Memo.Add('ASN:country');
        if Memo.HandleOn() then begin
            AddrArray[1] := AddrArray[1] + 'ASN;';
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnAfterFormatAddress', '', true, true)]
    local procedure FmtAfter()
    begin
        Memo.Add('ASN:after');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', true, true)]
    local procedure SiInit()
    begin
        Memo.Login('init', 'ASN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', true, true)]
    local procedure CtOpen()
    begin
        Memo.Login('open', 'ASN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', true, true)]
    local procedure SiLogin()
    begin
        Memo.Login('login', 'ASN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', true, true)]
    local procedure CtCompleted()
    begin
        Memo.Login('completed', 'ASN');
    end;

}

codeunit 79956 "LT SBC Manual"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnIntegration', '', false, false)]
    local procedure ManualId(var Collected: Text)
    begin
        Collected += 'AMI;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnIntegration', '', false, false)]
    local procedure ManualName(var Collected: Text)
    begin
        Collected += 'AMN;';
    end;
}

codeunit 79957 "LT SBC Subs AMixed"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure Zulu()
    begin
        Memo.Login('login', 'AZ');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', '', false, false)]
    local procedure Alpha()
    begin
        Memo.Login('login', 'AA');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure Mike()
    begin
        Memo.Login('login', 'AM');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', '', false, false)]
    local procedure Bravo()
    begin
        Memo.Login('login', 'AB');
    end;
}

codeunit 79980 "LT SBC Subs AIH"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnIntegration', '', false, false)]
    local procedure OwnIntegration(var Collected: Text)
    begin
        Collected += 'AIH;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnBusiness', '', false, false)]
    local procedure OwnBusiness(var Collected: Text)
    begin
        Collected += 'AIH;';
    end;

    [EventSubscriber(ObjectType::Codeunit, 79951, 'OnSender', '', false, false)]
    local procedure OwnSender(Sender: Codeunit "LT SBC XB Publisher"; var Collected: Text)
    begin
        Collected += 'AIH(' + Sender.Name() + ');';
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', false, false)]
    local procedure FmtBefore()
    begin
        Memo.Add('AIH:before');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnFormatAddrOnAfterGetCountry', '', false, false)]
    local procedure FmtGetCountry(var AddrArray: array[8] of Text[100]; var IsHandled: Boolean)
    begin
        Memo.Add('AIH:country');
        if Memo.HandleOn() then begin
            AddrArray[1] := AddrArray[1] + 'AIH;';
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnAfterFormatAddress', '', false, false)]
    local procedure FmtAfter()
    begin
        Memo.Add('AIH:after');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterInitialization', '', false, false)]
    local procedure SiInit()
    begin
        Memo.Login('init', 'AIH');
    end;

    [EventSubscriber(ObjectType::Codeunit, 2000000003, 'OnCompanyOpen', '', false, false)]
    local procedure CtOpen()
    begin
        Memo.Login('open', 'AIH');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', '', false, false)]
    local procedure SiLogin()
    begin
        Memo.Login('login', 'AIH');
    end;

    [EventSubscriber(ObjectType::Codeunit, 2000000003, 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CtCompleted()
    begin
        Memo.Login('completed', 'AIH');
    end;

}

codeunit 79981 "LT SBC Subs ANH"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnIntegration', '', false, false)]
    local procedure OwnIntegration(var Collected: Text)
    begin
        Collected += 'ANH;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnBusiness', '', false, false)]
    local procedure OwnBusiness(var Collected: Text)
    begin
        Collected += 'ANH;';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT SBC XB Publisher", 'OnSender', '', false, false)]
    local procedure OwnSender(Sender: Codeunit "LT SBC XB Publisher"; var Collected: Text)
    begin
        Collected += 'ANH(' + Sender.Name() + ');';
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', false, false)]
    local procedure FmtBefore()
    begin
        Memo.Add('ANH:before');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnFormatAddrOnAfterGetCountry', '', false, false)]
    local procedure FmtGetCountry(var AddrArray: array[8] of Text[100]; var IsHandled: Boolean)
    begin
        Memo.Add('ANH:country');
        if Memo.HandleOn() then begin
            AddrArray[1] := AddrArray[1] + 'ANH;';
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnAfterFormatAddress', '', false, false)]
    local procedure FmtAfter()
    begin
        Memo.Add('ANH:after');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure SiInit()
    begin
        Memo.Login('init', 'ANH');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure CtOpen()
    begin
        Memo.Login('open', 'ANH');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure SiLogin()
    begin
        Memo.Login('login', 'ANH');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CtCompleted()
    begin
        Memo.Login('completed', 'ANH');
    end;

}
