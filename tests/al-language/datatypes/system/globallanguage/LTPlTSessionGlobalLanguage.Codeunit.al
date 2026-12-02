// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-data-type
// Scope: in-scope
// Fixtures used: self-contained codeunit 74210
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Members: Session.LogMessage (all overloads, Verbosity, DataClassification, TelemetryScope), ApplicationArea (get/set), GlobalLanguage (get/set),
// WindowsLanguage, SessionId / IsSessionActive relations.
// BC versions: 29 (27 and 28 by CI)

codeunit 56388 "LT PlT Session GlobalLanguage"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure GlobalLanguage_SetAndRestore()
    var
        Observer: Codeunit "Probe Observer";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        Observer.Observe('positive', Format(Old > 0));
        GlobalLanguage(1033);
        Observer.Observe('english_us', Format(GlobalLanguage()));
        GlobalLanguage(1031);
        Observer.Observe('german', Format(GlobalLanguage()));
        Observer.Observe('date_text_german', Format(DMY2Date(1, 3, 2020), 0, '<Month Text>'));
        GlobalLanguage(1033);
        Observer.Observe('date_text_english', Format(DMY2Date(1, 3, 2020), 0, '<Month Text>'));
        GlobalLanguage(Old);
        Observer.Observe('restored', Format(GlobalLanguage() = Old));
        Observer.Expect('positive', 'Yes');
        Observer.Expect('english_us', '1033');
        Observer.Expect('german', '1031');
        Observer.Expect('date_text_german', 'März');
        Observer.Expect('date_text_english', 'March');
        Observer.Expect('restored', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure GlobalLanguage_InvalidIds()
    var
        Observer: Codeunit "Probe Observer";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        asserterror GlobalLanguage(0);
        Observer.ObserveError('zero');
        asserterror GlobalLanguage(-1);
        Observer.ObserveError('negative');
        asserterror GlobalLanguage(99999);
        Observer.ObserveError('unknown');
        Observer.Observe('unchanged', Format(GlobalLanguage() = Old));
        GlobalLanguage(Old);
        Observer.Expect('zero|text', '''0'' is not a valid language code. You must specify a locale identifier (LCID) or code in the format of language-country/region, such as en-US, de-DE, or da-DK.');
        Observer.Expect('zero|code', 'NotSupportedLanguage');
        Observer.Expect('negative|text', '''-1'' is not a valid language code. You must specify a locale identifier (LCID) or code in the format of language-country/region, such as en-US, de-DE, or da-DK.');
        Observer.Expect('negative|code', 'NotSupportedLanguage');
        Observer.Expect('unknown|text', '''99999'' is not a valid language code. You must specify a locale identifier (LCID) or code in the format of language-country/region, such as en-US, de-DE, or da-DK.');
        Observer.Expect('unknown|code', 'NotSupportedLanguage');
        Observer.Expect('unchanged', 'Yes');
        Observer.Verify();
    end;

    // Writer SN (2026-10-25, runtime hand-off refuse-platform "GlobalLanguage(0/-1/99999): which positive ids raise NotSupportedLanguage"):
    [TryFunction]
    local procedure TrySetLanguage(Id: Integer)
    begin
        GlobalLanguage(Id);
    end;

    local procedure LanguageOutcome(Id: Integer; Old: Integer): Text
    var
        Now: Integer;
    begin
        ClearLastError();
        if TrySetLanguage(Id) then begin
            Now := GlobalLanguage();
            GlobalLanguage(Old);
            exit('ok ' + Format(Now));
        end;
        exit(GetLastErrorCode() + ' ' + GetLastErrorText());
    end;

    [Test]
    procedure GlobalLanguage_PositiveIds()
    var
        Observer: Codeunit "Probe Observer";
        Old: Integer;
    begin
        Old := GlobalLanguage();
        Observer.Observe('1', LanguageOutcome(1, Old));
        Observer.Observe('9', LanguageOutcome(9, Old));
        Observer.Observe('127', LanguageOutcome(127, Old));
        Observer.Observe('1000', LanguageOutcome(1000, Old));
        Observer.Observe('1030', LanguageOutcome(1030, Old));
        Observer.Observe('1036', LanguageOutcome(1036, Old));
        Observer.Observe('2057', LanguageOutcome(2057, Old));
        Observer.Observe('3082', LanguageOutcome(3082, Old));
        Observer.Observe('4096', LanguageOutcome(4096, Old));
        Observer.Observe('8192', LanguageOutcome(8192, Old));
        Observer.Observe('9999', LanguageOutcome(9999, Old));
        Observer.Observe('32767', LanguageOutcome(32767, Old));
        Observer.Observe('65535', LanguageOutcome(65535, Old));
        Observer.Observe('restored', Format(GlobalLanguage() = Old));
        Observer.Expect('1', 'ok 1');
        Observer.Expect('9', 'ok 9');
        Observer.Expect('127', 'ok 127');
        Observer.Expect('1000', 'NotSupportedLanguage ''1000'' is not a valid language code. You must specify a locale identifier (LCID) or code in the format of language-country/region, such as en-US, de-DE, or da-DK.');
        Observer.Expect('1030', 'ok 1030');
        Observer.Expect('1036', 'ok 1036');
        Observer.Expect('2057', 'ok 2057');
        Observer.Expect('3082', 'ok 3082');
        Observer.Expect('4096', 'NotSupportedLanguage ''4096'' is not a valid language code. You must specify a locale identifier (LCID) or code in the format of language-country/region, such as en-US, de-DE, or da-DK.');
        Observer.Expect('8192', 'NotSupportedLanguage ''8192'' is not a valid language code. You must specify a locale identifier (LCID) or code in the format of language-country/region, such as en-US, de-DE, or da-DK.');
        Observer.Expect('9999', 'NotSupportedLanguage ''9999'' is not a valid language code. You must specify a locale identifier (LCID) or code in the format of language-country/region, such as en-US, de-DE, or da-DK.');
        Observer.Expect('32767', 'NotSupportedLanguage ''32767'' is not a valid language code. You must specify a locale identifier (LCID) or code in the format of language-country/region, such as en-US, de-DE, or da-DK.');
        Observer.Expect('65535', 'NotSupportedLanguage ''65535'' is not a valid language code. You must specify a locale identifier (LCID) or code in the format of language-country/region, such as en-US, de-DE, or da-DK.');
        Observer.Expect('restored', 'Yes');
        Observer.Verify();
    end;
}
