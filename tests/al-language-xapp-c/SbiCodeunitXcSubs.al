// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Fixtures: XApp C of the by-id codeunit probe: subscriber codeunits 79960 (by id) and 79961 (by name) of Format Address (365), System
//   Initialization (150) and Company Triggers (2000000003).
// Probe (al-runner issue 10531, follow-up of corpus pull request 2079): subscribers that name a Microsoft or dependency-app CODEUNIT by object
//   id ([EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', ...)]) next to subscribers that name it by name. Fixtures of the probe
//   tests/al-language/events/subscriber-by-id/SbiCodeunitTests.al: each subscriber codeunit notes its tag. Tags: X* = XApp A, D* = XApp B,
//   C* = XApp C, A* = the app under test; second letter I = by id, N = by name, SI / SN = by id / by name with SkipOnMissingLicense and
//   SkipOnMissingPermission true, A/B/M/Z = the methods of the "mixed" codeunits (declared Zulu, Alpha, Mike, Bravo; two by id, two by name);
//   AL / AH (third letter L / H) = app codeunit ids below (79952 - 79957) / above (79980, 79981) the dependency codeunits (79960 - 79978).
// Install code is not used here (check-install-triggers.py).
// BC versions: 27 - 29


codeunit 79960 "LT SBC XC Subs CI"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', false, false)]
    local procedure FmtBefore()
    begin
        Memo.Add('CI:before');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnFormatAddrOnAfterGetCountry', '', false, false)]
    local procedure FmtGetCountry(var AddrArray: array[8] of Text[100]; var IsHandled: Boolean)
    begin
        Memo.Add('CI:country');
        if Memo.HandleOn() then begin
            AddrArray[1] := AddrArray[1] + 'CI;';
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnAfterFormatAddress', '', false, false)]
    local procedure FmtAfter()
    begin
        Memo.Add('CI:after');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterInitialization', '', false, false)]
    local procedure SiInit()
    begin
        Memo.Login('init', 'CI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 2000000003, 'OnCompanyOpen', '', false, false)]
    local procedure CtOpen()
    begin
        Memo.Login('open', 'CI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', '', false, false)]
    local procedure SiLogin()
    begin
        Memo.Login('login', 'CI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 2000000003, 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CtCompleted()
    begin
        Memo.Login('completed', 'CI');
    end;

}

codeunit 79961 "LT SBC XC Subs CN"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', false, false)]
    local procedure FmtBefore()
    begin
        Memo.Add('CN:before');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnFormatAddrOnAfterGetCountry', '', false, false)]
    local procedure FmtGetCountry(var AddrArray: array[8] of Text[100]; var IsHandled: Boolean)
    begin
        Memo.Add('CN:country');
        if Memo.HandleOn() then begin
            AddrArray[1] := AddrArray[1] + 'CN;';
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnAfterFormatAddress', '', false, false)]
    local procedure FmtAfter()
    begin
        Memo.Add('CN:after');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure SiInit()
    begin
        Memo.Login('init', 'CN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure CtOpen()
    begin
        Memo.Login('open', 'CN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure SiLogin()
    begin
        Memo.Login('login', 'CN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CtCompleted()
    begin
        Memo.Login('completed', 'CN');
    end;

}
