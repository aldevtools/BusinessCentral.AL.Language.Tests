// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-startsession-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the LT SHV tables and codeunits of this folder.
// Probe: al-runner issue 11570. What do host functions answer in a session StartSession started, in the started codeunit's OnRun
//   and in its OnCompanyOpen, OnAfterLogin and OnCompanyOpenCompleted subscribers? Each test names a case and a place. A case is
//   run once: the test session changes what the case says, starts the session and waits for it; each place writes its values to
//   rows, and the test reads them. TEST is the test session before StartSession, AFTER is it after the started session ended.
// BC result (measured on BC 28.5):
//   1. The started session answers GuiAllowed false, CurrentClientType Background, and an empty ApplicationArea, also when the
//      caller had set one.
//   2. It inherits the caller's WorkDate and GlobalLanguage, also into another company.
//   3. SessionSettings answers the stored User Personalization. A stored language does not change GlobalLanguage, and a stored
//      time zone does not change how a DateTime is built.
//   4. A WorkDate or GlobalLanguage set in its OnCompanyOpen subscriber holds in its later steps, not in the caller.
//   5. A session started from a started session, from OnRun or from one of the three subscribers, opens its company the same way
//      and inherits what its starter holds then.
// Values of the test container (another container can answer otherwise): WindowsLanguage, DefaultClientType, the test
//   session's CurrentClientType and GlobalLanguage, the profile, the formats of a decimal and a date, the session time zone, and
//   that a second company exists (the OTHERCOMP and VARCOMP cases).
// Not measured: SessionSettings.RequestSessionUpdate from the test session. It needs a SessionSettingsHandler, and on the probe
//   host a codeunit with one ran under a test runner that refuses StartSession.
// The order of the nested cases' rows is not asserted: a nested session runs at the same time as its starter.
// BC 28 and later only: StartSession needs TestIsolation = Disabled, which BC 27 has no runner for.
#if BC28PLUS
codeunit 96090 "LT SHV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Done: List of [Code[20]];

    local procedure RunCase(CaseNo: Code[20])
    var
        Arm: Record "LT SHV Arm";
        L: Record "LT SHV Log";
        SRec: Record "LT SHV Rec";
        Comp: Record Company;
        SavedPers: Record "User Personalization";
        Pers: Record "User Personalization";
        Collect: Codeunit "LT SHV Collect";
        SS: SessionSettings;
        HadPers: Boolean;
        OldWorkDate: Date;
        OldLang: Integer;
        OldAreas: Text;
        Id: Integer;
        I: Integer;
        Ok: Boolean;
        Err: Text;
    begin
        if Done.Contains(CaseNo) then
            exit;
        Done.Add(CaseNo);
        L.SetRange(CaseNo, CaseNo);
        L.DeleteAll();
        Arm.DeleteAll();
        Arm.PK := 'A';
        Arm.CaseNo := CaseNo;
        Arm.TestSession := SessionId();
        Arm.Depth := 1;
        Arm.TestCompany := CopyStr(CompanyName(), 1, MaxStrLen(Arm.TestCompany));
        Arm.TestUser := CopyStr(UserId(), 1, MaxStrLen(Arm.TestUser));
        Arm.TestUserSid := UserSecurityId();
        Arm.TestToday := Today();
        Comp.SetFilter(Name, '<>%1', CompanyName());
        if Comp.FindFirst() then
            Arm.OtherCompany := CopyStr(Comp.Name, 1, MaxStrLen(Arm.OtherCompany));
        Arm.Insert();
        SRec.DeleteAll();
        SRec.PK := 'R1';
        SRec.Txt := 'stored';
        SRec.Insert();
        Commit();

        OldWorkDate := WorkDate();
        OldLang := GlobalLanguage();
        OldAreas := ApplicationArea();
        case CaseNo of
            'VAR', 'VARCOMP':
                begin
                    ApplicationArea('#Basic');
                    WorkDate(DMY2Date(15, 1, 2020));
                    GlobalLanguage(1031);
                end;
            'PERS':
                begin
                    HadPers := Pers.Get(UserSecurityId());
                    SavedPers := Pers;
                    if not HadPers then begin
                        Pers.Init();
                        Pers."User SID" := UserSecurityId();
                        Pers.Insert();
                    end;
                    Pers."Language ID" := 1031;
                    Pers."Locale ID" := 1031;
                    Pers."Time Zone" := 'Tokyo Standard Time';
                    Pers.Modify();
                end;
        end;
        Arm.TestWorkDate := WorkDate();
        Arm.Modify();
        Commit();
        Collect.Values(CaseNo, 'TEST');
        Commit();
        ClearLastError();
        SRec.PK := 'R2';
        SRec.Txt := 'handed';
        case CaseNo of
            'COMP':
                Ok := StartSession(Id, Codeunit::"LT SHV Ran", CompanyName());
            'REC':
                Ok := StartSession(Id, Codeunit::"LT SHV Ran Rec", CompanyName(), SRec);
            'OTHERCOMP', 'VARCOMP':
                if Arm.OtherCompany = '' then
                    Collect.Put(CaseNo, 'TEST', 'OTHERCOMP', 'no second company')
                else
                    Ok := StartSession(Id, Codeunit::"LT SHV Ran", Arm.OtherCompany);
            else
                Ok := StartSession(Id, Codeunit::"LT SHV Ran");
        end;
        Err := GetLastErrorText();
        Collect.Put(CaseNo, 'TEST', 'START', Format(Ok) + ' ' + Err);
        Commit();
        if Ok then begin
            while Session.IsSessionActive(Id) and (I < 150) do begin
                Sleep(200);
                I += 1;
            end;
            if CaseNo in ['NESTVAR', 'NESTRUN', 'NESTOPEN', 'NESTLOGIN', 'NESTCOMPL'] then begin
                SelectLatestVersion();
                L.Reset();
                L.SetRange(CaseNo, CaseNo);
                L.SetRange(Place, 'RUN2');
                L.SetRange(Fn, 'END');
                I := 0;
                while L.IsEmpty() and (I < 50) do begin
                    Sleep(200);
                    I += 1;
                    SelectLatestVersion();
                end;
            end;
        end;
        SelectLatestVersion();
        Collect.Values(CaseNo, 'AFTER');

        Arm.Get('A');
        Arm.Delete();
        if CaseNo = 'PERS' then begin
            Pers.Get(UserSecurityId());
            if HadPers then begin
                Pers."Language ID" := SavedPers."Language ID";
                Pers."Locale ID" := SavedPers."Locale ID";
                Pers."Time Zone" := SavedPers."Time Zone";
                Pers.Modify();
            end else
                Pers.Delete();
        end;
        WorkDate(OldWorkDate);
        GlobalLanguage(OldLang);
        ApplicationArea(OldAreas);
        Commit();
    end;

    local procedure Show(CaseNo: Code[20]; Place: Code[20])
    var
        L: Record "LT SHV Log";
        Order: Text;
        Last: Code[20];
    begin
        RunCase(CaseNo);
        SelectLatestVersion();
        L.SetRange(CaseNo, CaseNo);
        if Place = 'ORDER' then begin
            if L.FindSet() then
                repeat
                    if (L.Place <> Last) and (L.Place <> 'TEST') and (L.Place <> 'AFTER') then begin
                        Order += L.Place + ' ';
                        Last := L.Place;
                    end;
                until L.Next() = 0;
            Observer.Observe('ORDER', Order);
        end else begin
            L.SetRange(Place, Place);
            if L.FindSet() then
                repeat
                    Observer.Observe(L.Fn, L.Val);
                until L.Next() = 0
            else
                Observer.Observe('NONE', 'no rows');
        end;
    end;

    [Test]
    procedure StartedSession_BASE_TEST()
    begin
        Show('BASE', 'TEST');
        Observer.Expect('GUI', 'Yes');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Web');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'long list');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'Yes');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('START', 'Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_BASE_ORDER()
    begin
        Show('BASE', 'ORDER');
        Observer.Expect('ORDER', 'OPEN LOGIN COMPL RUN ');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_BASE_OPEN()
    begin
        Show('BASE', 'OPEN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_BASE_LOGIN()
    begin
        Show('BASE', 'LOGIN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_BASE_COMPL()
    begin
        Show('BASE', 'COMPL');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_BASE_RUN()
    begin
        Show('BASE', 'RUN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_BASE_AFTER()
    begin
        Show('BASE', 'AFTER');
        Observer.Expect('GUI', 'Yes');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Web');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'long list');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'Yes');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_VAR_TEST()
    begin
        Show('VAR', 'TEST');
        Observer.Expect('GUI', 'Ja');
        Observer.Expect('WORKDATE', '2020-01-15');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1031');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Web');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', '#Basic');
        Observer.Expect('SS.COMPANY', 'Ja');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'Nein');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Ja');
        Observer.Expect('USERID', 'Ja');
        Observer.Expect('USERSID', 'Ja');
        Observer.Expect('SIDSAME', 'Ja');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Ja ; 12/31/25');
        Observer.Expect('PLATTEXT', '''LT SHV Rec'' ist nicht vorhanden. Identifizierende Felder und Werte: PK=''NOPE''');
        Observer.Expect('START', 'Ja ');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_VAR_OPEN()
    begin
        Show('VAR', 'OPEN');
        Observer.Expect('GUI', 'Nein');
        Observer.Expect('WORKDATE', '2020-01-15');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1031');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Ja');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'Nein');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Ja');
        Observer.Expect('USERID', 'Ja');
        Observer.Expect('USERSID', 'Ja');
        Observer.Expect('SIDSAME', 'Nein');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Ja ; 12/31/25');
        Observer.Expect('PLATTEXT', '''LT SHV Rec'' ist nicht vorhanden. Identifizierende Felder und Werte: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_VAR_LOGIN()
    begin
        Show('VAR', 'LOGIN');
        Observer.Expect('GUI', 'Nein');
        Observer.Expect('WORKDATE', '2020-01-15');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1031');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Ja');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'Nein');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Ja');
        Observer.Expect('USERID', 'Ja');
        Observer.Expect('USERSID', 'Ja');
        Observer.Expect('SIDSAME', 'Nein');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Ja ; 12/31/25');
        Observer.Expect('PLATTEXT', '''LT SHV Rec'' ist nicht vorhanden. Identifizierende Felder und Werte: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_VAR_COMPL()
    begin
        Show('VAR', 'COMPL');
        Observer.Expect('GUI', 'Nein');
        Observer.Expect('WORKDATE', '2020-01-15');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1031');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Ja');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'Nein');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Ja');
        Observer.Expect('USERID', 'Ja');
        Observer.Expect('USERSID', 'Ja');
        Observer.Expect('SIDSAME', 'Nein');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Ja ; 12/31/25');
        Observer.Expect('PLATTEXT', '''LT SHV Rec'' ist nicht vorhanden. Identifizierende Felder und Werte: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_VAR_RUN()
    begin
        Show('VAR', 'RUN');
        Observer.Expect('GUI', 'Nein');
        Observer.Expect('WORKDATE', '2020-01-15');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1031');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Ja');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'Nein');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Ja');
        Observer.Expect('USERID', 'Ja');
        Observer.Expect('USERSID', 'Ja');
        Observer.Expect('SIDSAME', 'Nein');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Ja ; 12/31/25');
        Observer.Expect('PLATTEXT', '''LT SHV Rec'' ist nicht vorhanden. Identifizierende Felder und Werte: PK=''NOPE''');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_VAR_AFTER()
    begin
        Show('VAR', 'AFTER');
        Observer.Expect('GUI', 'Ja');
        Observer.Expect('WORKDATE', '2020-01-15');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1031');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Web');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', '#Basic');
        Observer.Expect('SS.COMPANY', 'Ja');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'Nein');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Ja');
        Observer.Expect('USERID', 'Ja');
        Observer.Expect('USERSID', 'Ja');
        Observer.Expect('SIDSAME', 'Ja');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Ja ; 12/31/25');
        Observer.Expect('PLATTEXT', '''LT SHV Rec'' ist nicht vorhanden. Identifizierende Felder und Werte: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_PERS_TEST()
    begin
        Show('PERS', 'TEST');
        Observer.Expect('GUI', 'Yes');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Web');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'long list');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1031');
        Observer.Expect('SS.LANG', '1031');
        Observer.Expect('SS.TZ', 'Tokyo Standard Time');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'Yes');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('START', 'Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_PERS_OPEN()
    begin
        Show('PERS', 'OPEN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1031');
        Observer.Expect('SS.LANG', '1031');
        Observer.Expect('SS.TZ', 'Tokyo Standard Time');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_PERS_LOGIN()
    begin
        Show('PERS', 'LOGIN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1031');
        Observer.Expect('SS.LANG', '1031');
        Observer.Expect('SS.TZ', 'Tokyo Standard Time');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_PERS_COMPL()
    begin
        Show('PERS', 'COMPL');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1031');
        Observer.Expect('SS.LANG', '1031');
        Observer.Expect('SS.TZ', 'Tokyo Standard Time');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_PERS_RUN()
    begin
        Show('PERS', 'RUN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1031');
        Observer.Expect('SS.LANG', '1031');
        Observer.Expect('SS.TZ', 'Tokyo Standard Time');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_PERS_AFTER()
    begin
        Show('PERS', 'AFTER');
        Observer.Expect('GUI', 'Yes');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Web');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'long list');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1031');
        Observer.Expect('SS.LANG', '1031');
        Observer.Expect('SS.TZ', 'Tokyo Standard Time');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'Yes');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_SETOPEN_ORDER()
    begin
        Show('SETOPEN', 'ORDER');
        Observer.Expect('ORDER', 'OPEN LOGIN COMPL RUN ');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_SETOPEN_OPEN()
    begin
        Show('SETOPEN', 'OPEN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('SETNOW', '2019-03-03 1030');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_SETOPEN_LOGIN()
    begin
        Show('SETOPEN', 'LOGIN');
        Observer.Expect('GUI', 'Nej');
        Observer.Expect('WORKDATE', '2019-03-03');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1030');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Ja');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'Nej');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Ja');
        Observer.Expect('USERID', 'Ja');
        Observer.Expect('USERSID', 'Ja');
        Observer.Expect('SIDSAME', 'Nej');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Ja ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_SETOPEN_COMPL()
    begin
        Show('SETOPEN', 'COMPL');
        Observer.Expect('GUI', 'Nej');
        Observer.Expect('WORKDATE', '2019-03-03');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1030');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Ja');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'Nej');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Ja');
        Observer.Expect('USERID', 'Ja');
        Observer.Expect('USERSID', 'Ja');
        Observer.Expect('SIDSAME', 'Nej');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Ja ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_SETOPEN_RUN()
    begin
        Show('SETOPEN', 'RUN');
        Observer.Expect('GUI', 'Nej');
        Observer.Expect('WORKDATE', '2019-03-03');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1030');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Ja');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'Nej');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Ja');
        Observer.Expect('USERID', 'Ja');
        Observer.Expect('USERSID', 'Ja');
        Observer.Expect('SIDSAME', 'Nej');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Ja ; 12/31/25');
        Observer.Expect('PLATTEXT', 'LT SHV Rec findes ikke. Id-felter og -værdier: PK=''NOPE''');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_SETOPEN_AFTER()
    begin
        Show('SETOPEN', 'AFTER');
        Observer.Expect('GUI', 'Yes');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Web');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'long list');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'Yes');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_COMP_TEST()
    begin
        Show('COMP', 'TEST');
        Observer.Expect('GUI', 'Yes');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Web');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'long list');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'Yes');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('START', 'Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_COMP_ORDER()
    begin
        Show('COMP', 'ORDER');
        Observer.Expect('ORDER', 'OPEN LOGIN COMPL RUN ');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_COMP_RUN()
    begin
        Show('COMP', 'RUN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_REC_TEST()
    begin
        Show('REC', 'TEST');
        Observer.Expect('GUI', 'Yes');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Web');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'long list');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'Yes');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('START', 'Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_REC_ORDER()
    begin
        Show('REC', 'ORDER');
        Observer.Expect('ORDER', 'OPEN LOGIN COMPL RUN ');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_REC_OPEN()
    begin
        Show('REC', 'OPEN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_REC_RUN()
    begin
        Show('REC', 'RUN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('REC', 'R2 handed');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_OTHERCOMP_TEST()
    begin
        Show('OTHERCOMP', 'TEST');
        Observer.Expect('GUI', 'Yes');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Web');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'long list');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'Yes');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('START', 'Yes ');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_OTHERCOMP_ORDER()
    begin
        Show('OTHERCOMP', 'ORDER');
        Observer.Expect('ORDER', 'OPEN LOGIN COMPL RUN ');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_OTHERCOMP_RUN()
    begin
        Show('OTHERCOMP', 'RUN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'No');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_VARCOMP_TEST()
    begin
        Show('VARCOMP', 'TEST');
        Observer.Expect('GUI', 'Ja');
        Observer.Expect('WORKDATE', '2020-01-15');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1031');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Web');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', '#Basic');
        Observer.Expect('SS.COMPANY', 'Ja');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'Nein');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Ja');
        Observer.Expect('USERID', 'Ja');
        Observer.Expect('USERSID', 'Ja');
        Observer.Expect('SIDSAME', 'Ja');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Ja ; 12/31/25');
        Observer.Expect('PLATTEXT', '''LT SHV Rec'' ist nicht vorhanden. Identifizierende Felder und Werte: PK=''NOPE''');
        Observer.Expect('START', 'Ja ');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_VARCOMP_ORDER()
    begin
        Show('VARCOMP', 'ORDER');
        Observer.Expect('ORDER', 'OPEN LOGIN COMPL RUN ');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_VARCOMP_OPEN()
    begin
        Show('VARCOMP', 'OPEN');
        Observer.Expect('GUI', 'Nein');
        Observer.Expect('WORKDATE', '2020-01-15');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1031');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Ja');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'Nein');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Nein');
        Observer.Expect('USERID', 'Ja');
        Observer.Expect('USERSID', 'Ja');
        Observer.Expect('SIDSAME', 'Nein');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Ja ; 12/31/25');
        Observer.Expect('PLATTEXT', '''LT SHV Rec'' ist nicht vorhanden. Identifizierende Felder und Werte: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_VARCOMP_RUN()
    begin
        Show('VARCOMP', 'RUN');
        Observer.Expect('GUI', 'Nein');
        Observer.Expect('WORKDATE', '2020-01-15');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1031');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Ja');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'Nein');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Nein');
        Observer.Expect('USERID', 'Ja');
        Observer.Expect('USERSID', 'Ja');
        Observer.Expect('SIDSAME', 'Nein');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Ja ; 12/31/25');
        Observer.Expect('PLATTEXT', '''LT SHV Rec'' ist nicht vorhanden. Identifizierende Felder und Werte: PK=''NOPE''');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTVAR_RUN()
    begin
        Show('NESTVAR', 'RUN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('NESTSTART', 'true');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTVAR_OPEN2()
    begin
        Show('NESTVAR', 'OPEN2');
        Observer.Expect('GUI', 'Nej');
        Observer.Expect('WORKDATE', '2018-02-02');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1030');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Ja');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'Nej');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Ja');
        Observer.Expect('USERID', 'Ja');
        Observer.Expect('USERSID', 'Ja');
        Observer.Expect('SIDSAME', 'Nej');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Ja ; 12/31/25');
        Observer.Expect('PLATTEXT', 'LT SHV Rec findes ikke. Id-felter og -værdier: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTVAR_RUN2()
    begin
        Show('NESTVAR', 'RUN2');
        Observer.Expect('GUI', 'Nej');
        Observer.Expect('WORKDATE', '2018-02-02');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1030');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Ja');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'Nej');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Ja');
        Observer.Expect('USERID', 'Ja');
        Observer.Expect('USERSID', 'Ja');
        Observer.Expect('SIDSAME', 'Nej');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Ja ; 12/31/25');
        Observer.Expect('PLATTEXT', 'LT SHV Rec findes ikke. Id-felter og -værdier: PK=''NOPE''');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTRUN_RUN()
    begin
        Show('NESTRUN', 'RUN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('NESTSTART', 'true');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTRUN_OPEN2()
    begin
        Show('NESTRUN', 'OPEN2');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTRUN_LOGIN2()
    begin
        Show('NESTRUN', 'LOGIN2');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTRUN_COMPL2()
    begin
        Show('NESTRUN', 'COMPL2');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTRUN_RUN2()
    begin
        Show('NESTRUN', 'RUN2');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTOPEN_OPEN()
    begin
        Show('NESTOPEN', 'OPEN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('NESTSTART', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTOPEN_OPEN2()
    begin
        Show('NESTOPEN', 'OPEN2');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTOPEN_RUN2()
    begin
        Show('NESTOPEN', 'RUN2');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTOPEN_RUN()
    begin
        Show('NESTOPEN', 'RUN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTLOGIN_LOGIN()
    begin
        Show('NESTLOGIN', 'LOGIN');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('NESTSTART', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTLOGIN_RUN2()
    begin
        Show('NESTLOGIN', 'RUN2');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTCOMPL_COMPL()
    begin
        Show('NESTCOMPL', 'COMPL');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('NESTSTART', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure StartedSession_NESTCOMPL_RUN2()
    begin
        Show('NESTCOMPL', 'RUN2');
        Observer.Expect('GUI', 'No');
        Observer.Expect('WORKDATE', 'caller');
        Observer.Expect('TODAY', 'today');
        Observer.Expect('GLANG', '1033');
        Observer.Expect('WLANG', '1033');
        Observer.Expect('CCT', 'Background');
        Observer.Expect('DCT', 'Windows');
        Observer.Expect('EXECMODE', 'Standard');
        Observer.Expect('EXECCTX', 'Normal');
        Observer.Expect('APPAREA', 'empty');
        Observer.Expect('SS.COMPANY', 'Yes');
        Observer.Expect('SS.PROFILE', 'BUSINESS MANAGER');
        Observer.Expect('SS.SCOPE', 'No');
        Observer.Expect('SS.APPID', '{437DBF0E-84FF-417A-965D-ED2BB9650972}');
        Observer.Expect('SS.LOCALE', '1033');
        Observer.Expect('SS.LANG', '1033');
        Observer.Expect('SS.TZ', 'UTC');
        Observer.Expect('COMPANY', 'Yes');
        Observer.Expect('USERID', 'Yes');
        Observer.Expect('USERSID', 'Yes');
        Observer.Expect('SIDSAME', 'No');
        Observer.Expect('UTCOF12', '2026-01-15T12:00:00Z');
        Observer.Expect('FMT', '12,345.6 ; Yes ; 12/31/25');
        Observer.Expect('PLATTEXT', 'The LT SHV Rec does not exist. Identification fields and values: PK=''NOPE''');
        Observer.Expect('END', 'end');
        Observer.Verify();
    end;
}
#endif
