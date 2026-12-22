// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-eventsubscriber-attribute
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-subscribing-to-events
// Scope: in-scope
// Fixtures: XApp A of the by-id codeunit probe: the SingleInstance memo "LT SBC XA Memo" (79950, ids 79950 - 79979 of this app) and the
//   subscriber codeunits 79977 (by name) and 79978 (by id) of Format Address (365), System Initialization (150) and Company Triggers (2000000003).
// Probe (al-runner issue 10531, follow-up of corpus pull request 2079): subscribers that name a Microsoft or dependency-app CODEUNIT by object
//   id ([EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', ...)]) next to subscribers that name it by name. Fixtures of the probe
//   tests/al-language/events/subscriber-by-id/SbiCodeunitTests.al: each subscriber codeunit notes its tag. Tags: X* = XApp A, D* = XApp B,
//   C* = XApp C, A* = the app under test; second letter I = by id, N = by name, SI / SN = by id / by name with SkipOnMissingLicense and
//   SkipOnMissingPermission true, A/B/M/Z = the methods of the "mixed" codeunits (declared Zulu, Alpha, Mike, Bravo; two by id, two by name);
//   AL / AH (third letter L / H) = app codeunit ids below (79952 - 79957) / above (79980, 79981) the dependency codeunits (79960 - 79978).
// Install code is not used here (check-install-triggers.py).
// BC versions: 27 - 29


// singleinstance-shared-on-purpose: every subscriber of both apps notes into it, the one test codeunit reads it.
codeunit 79950 "LT SBC XA Memo"
{
    SingleInstance = true;

    var
        Calls: Text;
        LoginSeq: Text;
        HandleMode: Boolean;

    procedure Add(Tag: Text)
    begin
        Calls += Tag + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Calls;
        Calls := '';
    end;

    procedure Login(Moment: Text; Tag: Text)
    begin
        LoginSeq += Moment + ':' + Tag + ';';
    end;

    procedure LoginAll(): Text
    begin
        exit(LoginSeq);
    end;

    procedure LoginOf(Moment: Text) Result: Text
    var
        Part: Text;
    begin
        foreach Part in LoginSeq.Split(';') do
            if Part.StartsWith(Moment + ':') then
                Result += CopyStr(Part, StrLen(Moment) + 2) + ';';
    end;

    procedure SetHandle(On: Boolean)
    begin
        HandleMode := On;
    end;

    procedure HandleOn(): Boolean
    begin
        exit(HandleMode);
    end;
}


codeunit 79977 "LT SBC XA Subs XN"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnBeforeFormatAddr', '', false, false)]
    local procedure FmtBefore()
    begin
        Memo.Add('XN:before');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnFormatAddrOnAfterGetCountry', '', false, false)]
    local procedure FmtGetCountry(var AddrArray: array[8] of Text[100]; var IsHandled: Boolean)
    begin
        Memo.Add('XN:country');
        if Memo.HandleOn() then begin
            AddrArray[1] := AddrArray[1] + 'XN;';
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Format Address", 'OnAfterFormatAddress', '', false, false)]
    local procedure FmtAfter()
    begin
        Memo.Add('XN:after');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterInitialization', '', false, false)]
    local procedure SiInit()
    begin
        Memo.Login('init', 'XN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpen', '', false, false)]
    local procedure CtOpen()
    begin
        Memo.Login('open', 'XN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure SiLogin()
    begin
        Memo.Login('login', 'XN');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CtCompleted()
    begin
        Memo.Login('completed', 'XN');
    end;

}

codeunit 79978 "LT SBC XA Subs XI"
{
    var
        Memo: Codeunit "LT SBC XA Memo";

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnBeforeFormatAddr', '', false, false)]
    local procedure FmtBefore()
    begin
        Memo.Add('XI:before');
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnFormatAddrOnAfterGetCountry', '', false, false)]
    local procedure FmtGetCountry(var AddrArray: array[8] of Text[100]; var IsHandled: Boolean)
    begin
        Memo.Add('XI:country');
        if Memo.HandleOn() then begin
            AddrArray[1] := AddrArray[1] + 'XI;';
            IsHandled := true;
        end;
    end;

    [EventSubscriber(ObjectType::Codeunit, 365, 'OnAfterFormatAddress', '', false, false)]
    local procedure FmtAfter()
    begin
        Memo.Add('XI:after');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterInitialization', '', false, false)]
    local procedure SiInit()
    begin
        Memo.Login('init', 'XI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 2000000003, 'OnCompanyOpen', '', false, false)]
    local procedure CtOpen()
    begin
        Memo.Login('open', 'XI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 150, 'OnAfterLogin', '', false, false)]
    local procedure SiLogin()
    begin
        Memo.Login('login', 'XI');
    end;

    [EventSubscriber(ObjectType::Codeunit, 2000000003, 'OnCompanyOpenCompleted', '', false, false)]
    local procedure CtCompleted()
    begin
        Memo.Login('completed', 'XI');
    end;

}
