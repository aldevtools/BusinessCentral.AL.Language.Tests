// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Part of the probe in StartedSessionHostValuesTests.al. Used by no other test.
codeunit 96085 "LT SHV Collect"
{
    procedure Put(CaseNo: Code[20]; Place: Code[20]; Fn: Code[20]; Val: Text)
    var
        L: Record "LT SHV Log";
    begin
        L.CaseNo := CaseNo;
        L.Place := Place;
        L.Fn := Fn;
        L.Val := CopyStr(Val, 1, MaxStrLen(L.Val));
        L.Insert();
    end;

    procedure Values(CaseNo: Code[20]; Place: Code[20])
    var
        Arm: Record "LT SHV Arm";
        SS: SessionSettings;
    begin
        Arm.Get('A');
        Put(CaseNo, Place, 'GUI', Format(GuiAllowed()));
        Put(CaseNo, Place, 'WORKDATE', WorkDateText(WorkDate(), Arm.TestWorkDate));
        Put(CaseNo, Place, 'TODAY', DayText(Today(), Arm.TestToday));
        Put(CaseNo, Place, 'GLANG', Format(GlobalLanguage()));
        Put(CaseNo, Place, 'WLANG', Format(WindowsLanguage()));
        Put(CaseNo, Place, 'CCT', Format(CurrentClientType()));
        Put(CaseNo, Place, 'DCT', Format(Session.DefaultClientType()));
        Put(CaseNo, Place, 'EXECMODE', Format(Session.CurrentExecutionMode()));
        Put(CaseNo, Place, 'EXECCTX', Format(Session.GetExecutionContext()));
        Put(CaseNo, Place, 'APPAREA', AreaText());
        SS.Init();
        Put(CaseNo, Place, 'SS.COMPANY', Format(SS.Company() = Arm.TestCompany));
        Put(CaseNo, Place, 'SS.PROFILE', SS.ProfileId());
        Put(CaseNo, Place, 'SS.SCOPE', Format(SS.ProfileSystemScope()));
        Put(CaseNo, Place, 'SS.APPID', Format(SS.ProfileAppId()));
        Put(CaseNo, Place, 'SS.LOCALE', Format(SS.LocaleId()));
        Put(CaseNo, Place, 'SS.LANG', Format(SS.LanguageId()));
        Put(CaseNo, Place, 'SS.TZ', SS.TimeZone());
        Put(CaseNo, Place, 'COMPANY', Format(CompanyName() = Arm.TestCompany));
        Put(CaseNo, Place, 'USERID', Format(UserId() = Arm.TestUser));
        Put(CaseNo, Place, 'USERSID', Format(UserSecurityId() = Arm.TestUserSid));
        Put(CaseNo, Place, 'SIDSAME', Format(SessionId() = Arm.TestSession));
        Put(CaseNo, Place, 'UTCOF12', Format(CreateDateTime(DMY2Date(15, 1, 2026), 120000T), 0, 9));
        Put(CaseNo, Place, 'FMT', Format(12345.6) + ' ; ' + Format(true) + ' ; ' + Format(DMY2Date(31, 12, 2025)));
        Put(CaseNo, Place, 'PLATTEXT', PlatformText());
    end;

    local procedure DayText(D: Date; TestToday: Date): Text
    begin
        if D = TestToday then
            exit('today');
        exit(Format(D, 0, 9));
    end;

    // The WorkDate of a test session comes from the demo data, so it is compared with the caller's and not written out. The three
    // dates the tests set are written out.
    local procedure WorkDateText(D: Date; CallerDate: Date): Text
    begin
        if D in [DMY2Date(15, 1, 2020), DMY2Date(3, 3, 2019), DMY2Date(2, 2, 2018)] then
            exit(Format(D, 0, 9));
        if D = CallerDate then
            exit('caller');
        exit(Format(D, 0, 9));
    end;

    // The application areas of a test session depend on the company setup, so a long list is named only.
    local procedure AreaText(): Text
    var
        Areas: Text;
    begin
        Areas := ApplicationArea();
        if Areas = '' then
            exit('empty');
        if StrLen(Areas) > 40 then
            exit('long list');
        exit(Areas);
    end;

    local procedure PlatformText(): Text
    var
        Txt: Text;
    begin
        if TryMissing() then
            exit('no error');
        Txt := GetLastErrorText();
        ClearLastError();
        exit(Txt);
    end;

    [TryFunction]
    local procedure TryMissing()
    var
        R: Record "LT SHV Rec";
    begin
        R.Get('NOPE');
    end;
}
