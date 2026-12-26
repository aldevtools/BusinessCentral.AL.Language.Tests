// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testhttprequestmessage/testhttprequestmessage-data-type
// Scope: in-scope
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// TestHttpRequestMessage and TestHttpResponseMessage members usable without a handler (compile errors here are expected to be fixed by the lead).
// Fixtures used: Probe Observer (codeunit 69160)
// Area covered by TestResponse_SetStatus_*: HttpStatusCode set at run time on a response variable: every Integer from -1000 to 5000 and ten
// values far outside, both error texts in English and in every translation, which Windows
// languages have a translation, after the call that set the language has ended, inside a page background task and inside a report, the call and assignment forms, the value types Integer, BigInteger,
// Decimal, Option and Variant, what a refused value leaves behind, and the default ReasonPhrase of every accepted code.
// Skipped: `+=` (AL0129) and literals (AL0883, AL0884).
// BC versions: 29 (27 and 28 by CI)

codeunit 72027 "LT HtT Test Messages"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure FreshTestRequest()
    var
        Req: TestHttpRequestMessage;
    begin
        Observer.Observe('path', '[' + Req.Path + ']');
        Observer.Observe('queryCount', Format(Req.QueryParameters.Count()));
        Observer.Observe('secretUri', Format(Req.HasSecretUri));
        Observer.Expect('path', '[]');
        Observer.Expect('queryCount', '0');
        Observer.Expect('secretUri', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TestRequestQueryParameters()
    var
        Req: TestHttpRequestMessage;
    begin
        Req.QueryParameters.Add('a', '1');
        Observer.Observe('count', Format(Req.QueryParameters.Count()));
        Observer.Observe('a', Req.QueryParameters.Get('a'));
        Observer.Observe('hasB', Format(Req.QueryParameters.ContainsKey('b')));
        Observer.Expect('count', '1');
        Observer.Expect('a', '1');
        Observer.Expect('hasB', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure FreshTestResponse()
    var
        Resp: TestHttpResponseMessage;
    begin
        Observer.Observe('status', Format(Resp.HttpStatusCode));
        Observer.Observe('reason', '[' + Resp.ReasonPhrase + ']');
        Observer.Observe('success', Format(Resp.IsSuccessfulRequest));
        Observer.Observe('blocked', Format(Resp.IsBlockedByEnvironment));
        Observer.Expect('status', '200');
        Observer.Expect('reason', '[OK]');
        Observer.Expect('success', 'Yes');
        Observer.Expect('blocked', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure TestResponseContentAndHeaders()
    var
        Resp: TestHttpResponseMessage;
        Txt: Text;
    begin
        Resp.Content.WriteFrom('body');
        Resp.Content.ReadAs(Txt);
        Observer.Observe('text', Txt);
        Observer.Observe('keys', Format(Resp.Headers.Keys().Count()));
        Resp.Headers.Add('X-R', 'v');
        Observer.Observe('contains', Format(Resp.Headers.Contains('X-R')));
        Observer.Expect('text', 'body');
        Observer.Expect('keys', '0');
        Observer.Expect('contains', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TestResponseSetStatus()
    var
        Resp: TestHttpResponseMessage;
    begin
        Resp.HttpStatusCode := 404;
        Resp.ReasonPhrase := 'Not Found';
        Observer.Observe('status', Format(Resp.HttpStatusCode));
        Observer.Observe('reason', Resp.ReasonPhrase);
        Observer.Observe('success', Format(Resp.IsSuccessfulRequest));
        Resp.HttpStatusCode := 204;
        Observer.Observe('success204', Format(Resp.IsSuccessfulRequest));
        Observer.Expect('status', '404');
        Observer.Expect('reason', 'Not Found');
        Observer.Expect('success', 'Yes');
        Observer.Expect('success204', 'Yes');
        Observer.Verify();
    end;

    // Every status code set at run time (al-runner issue 11355). A literal that is no valid code does not compile (must-not-compile 0124, 1800 and
    // 1801), so the values below come from a variable. SetOutcome names what one value does; the scans list the values by outcome.
    [Test]
    procedure TestResponse_SetStatus_EveryCodeFromMinus1To1000()
    begin
        Initialize();
        Scan(-1, 1000);
        Observer.Expect('-1..1000', '-1..99=not valid 100..103=accepted 104..199=not valid 200..208=accepted 209..225=not valid 226..226=accepted 227..299=not valid 300..399=redirect 400..417=accepted 418..420=not valid 421..424=accepted 425..425=not valid 426..426=accepted 427..427=not valid 428..429=accepted 430..430=not valid 431..431=accepted 432..450=not valid 451..451=accepted 452..499=not valid 500..508=accepted 509..509=not valid 510..511=accepted 512..1000=not valid ');
        Observer.Verify();
    end;

    [Test]
    procedure TestResponse_SetStatus_CodesOutsideMinus1To1000()
    var
        Values: List of [Integer];
        Value: Integer;
        Outcomes: Text;
    begin
        Initialize();
        Scan(-1000, -2);
        Scan(1001, 5000);
        Values.AddRange(-2147483647 - 1, -2147483647, -65336, 10200, 65535, 65536, 65736, 100000, 1000000, 2147483647);
        foreach Value in Values do
            Outcomes += Format(Value, 0, 9) + '=' + SetOutcome(Value) + ' ';
        Observer.Observe('single', Outcomes);
        Observer.Expect('-1000..-2', '-1000..-2=not valid ');
        Observer.Expect('1001..5000', '1001..5000=not valid ');
        Observer.Expect('single', '-2147483648=not valid -2147483647=not valid -65336=not valid 10200=not valid 65535=not valid 65536=not valid 65736=not valid 100000=not valid 1000000=not valid 2147483647=not valid ');
        Observer.Verify();
    end;

    [Test]
    procedure TestResponse_SetStatus_RefusedCodes_FullTexts()
    var
        Resp: TestHttpResponseMessage;
        Codes: List of [Integer];
        Status: Integer;
    begin
        Initialize();
        Codes.AddRange(301, 302, 304, 399, 299, 1000);
        foreach Status in Codes do begin
            asserterror Resp.HttpStatusCode := Status;
            Observer.ObserveError(Format(Status));
        end;
        Observer.Expect('301|text', 'The value ''301'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.');
        Observer.Expect('301|code', 'InvalidValue');
        Observer.Expect('302|text', 'The value ''302'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.');
        Observer.Expect('302|code', 'InvalidValue');
        Observer.Expect('304|text', 'The value ''304'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.');
        Observer.Expect('304|code', 'InvalidValue');
        Observer.Expect('399|text', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.');
        Observer.Expect('399|code', 'InvalidValue');
        Observer.Expect('299|text', 'The value ''299'' is not a valid HTTP status code.');
        Observer.Expect('299|code', 'InvalidValue');
        Observer.Expect('1000|text', 'The value ''1000'' is not a valid HTTP status code.');
        Observer.Expect('1000|code', 'InvalidValue');
        Observer.Verify();
    end;

    [Test]
    procedure TestResponse_SetStatus_RefusedCode_KeepsTheResponse()
    var
        Resp: TestHttpResponseMessage;
    begin
        Initialize();
        Observer.Observe('fresh 399', Format(TrySetStatus(Resp, 399)) + ' ' + Describe(Resp));
        Resp.HttpStatusCode := 404;
        Resp.ReasonPhrase := 'Mine';
        Observer.Observe('404', Describe(Resp));
        Observer.Observe('399', Format(TrySetStatus(Resp, 399)) + ' ' + Describe(Resp));
        Observer.Observe('301', Format(TrySetStatus(Resp, 301)) + ' ' + Describe(Resp));
        Observer.Observe('425', Format(TrySetStatus(Resp, 425)) + ' ' + Describe(Resp));
        Observer.Observe('500', Format(TrySetStatus(Resp, 500)) + ' ' + Describe(Resp));
        Observer.Expect('fresh 399', 'No status=200 reason=[OK] success=Yes');
        Observer.Expect('404', 'status=404 reason=[Mine] success=Yes');
        Observer.Expect('399', 'No status=404 reason=[Mine] success=Yes');
        Observer.Expect('301', 'No status=404 reason=[Mine] success=Yes');
        Observer.Expect('425', 'No status=404 reason=[Mine] success=Yes');
        Observer.Expect('500', 'Yes status=500 reason=[Mine] success=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TestResponse_SetStatus_CallFormExpressionVariantAndArrayElement()
    var
        Resp: TestHttpResponseMessage;
        Responses: array[2] of TestHttpResponseMessage;
        V: Variant;
        Status: Integer;
    begin
        Initialize();
        Status := 399;
        asserterror Resp.HttpStatusCode(Status);
        Observer.ObserveError('call 399');
        Status := 307;
        asserterror Resp.HttpStatusCode(Status);
        Observer.ObserveError('call 307');
        Status := 402;
        Resp.HttpStatusCode(Status);
        Observer.Observe('call 402', Format(Resp.HttpStatusCode()));
        Status := 398;
        asserterror Resp.HttpStatusCode := Status + 1;
        Observer.ObserveError('expression 399');
        V := 399;
        asserterror Resp.HttpStatusCode := V;
        Observer.ObserveError('variant 399');
        V := 404;
        Resp.HttpStatusCode := V;
        Observer.Observe('variant 404', Format(Resp.HttpStatusCode()));
        Status := 399;
        asserterror Responses[2].HttpStatusCode := Status;
        Observer.ObserveError('array element 399');
        Observer.Expect('call 399|text', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.');
        Observer.Expect('call 399|code', 'InvalidValue');
        Observer.Expect('call 307|text', 'The value ''307'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.');
        Observer.Expect('call 307|code', 'InvalidValue');
        Observer.Expect('call 402', '402');
        Observer.Expect('expression 399|text', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.');
        Observer.Expect('expression 399|code', 'InvalidValue');
        Observer.Expect('variant 399|text', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.');
        Observer.Expect('variant 399|code', 'InvalidValue');
        Observer.Expect('variant 404', '404');
        Observer.Expect('array element 399|text', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.');
        Observer.Expect('array element 399|code', 'InvalidValue');
        Observer.Verify();
    end;

    [Test]
    procedure TestResponse_SetStatus_BigIntegerDecimalAndOptionValues()
    var
        Resp: TestHttpResponseMessage;
        Big: BigInteger;
        Dec: Decimal;
        Opt: Option A,B;
    begin
        Initialize();
        Big := 399;
        asserterror Resp.HttpStatusCode := Big;
        Observer.ObserveError('biginteger 399');
        Dec := 399;
        asserterror Resp.HttpStatusCode := Dec;
        Observer.ObserveError('decimal 399');
        Opt := Opt::B;
        asserterror Resp.HttpStatusCode := Opt;
        Observer.ObserveError('option 1');
        Big := 404;
        Resp.HttpStatusCode := Big;
        Observer.Observe('biginteger 404', Format(Resp.HttpStatusCode));
        Dec := 402;
        Resp.HttpStatusCode := Dec;
        Observer.Observe('decimal 402', Format(Resp.HttpStatusCode));
        Observer.Expect('biginteger 399|text', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.');
        Observer.Expect('biginteger 399|code', 'InvalidValue');
        Observer.Expect('decimal 399|text', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.');
        Observer.Expect('decimal 399|code', 'InvalidValue');
        Observer.Expect('option 1|text', 'The value ''1'' is not a valid HTTP status code.');
        Observer.Expect('option 1|code', 'InvalidValue');
        Observer.Expect('biginteger 404', '404');
        Observer.Expect('decimal 402', '402');
        Observer.Verify();
    end;

    [Test]
    procedure TestResponse_SetStatus_ReasonPhraseOfEveryAcceptedCode()
    var
        Resp: TestHttpResponseMessage;
        Status: Integer;
        Reasons: Text;
    begin
        Initialize();
        for Status := 100 to 599 do
            Reasons += ReasonOfNewResponse(Status);
        Observer.Observe('reasons', Reasons);
        Resp.HttpStatusCode := 404;
        Resp.HttpStatusCode := 500;
        Observer.Observe('404 then 500', Resp.ReasonPhrase);
        Observer.Expect('reasons', '100 Continue;101 Switching Protocols;102 Processing;103 Early Hints;200 OK;201 Created;202 Accepted;203 Non-Authoritative Information;204 No Content;205 Reset Content;206 Partial Content;207 Multi-Status;208 Already Reported;226 IM Used;400 Bad Request;401 Unauthorized;402 Payment Required;403 Forbidden;404 Not Found;405 Method Not Allowed;406 Not Acceptable;407 Proxy Authentication Required;408 Request Timeout;409 Conflict;410 Gone;411 Length Required;412 Precondition Failed;413 Request Entity Too Large;414 Request-Uri Too Long;415 Unsupported Media Type;416 Requested Range Not Satisfiable;417 Expectation Failed;421 Misdirected Request;422 Unprocessable Entity;423 Locked;424 Failed Dependency;426 Upgrade Required;428 Precondition Required;429 Too Many Requests;431 Request Header Fields Too Large;451 Unavailable For Legal Reasons;500 Internal Server Error;501 Not Implemented;502 Bad Gateway;503 Service Unavailable;504 Gateway Timeout;505 Http Version Not Supported;506 Variant Also Negotiates;507 Insufficient Storage;508 Loop Detected;510 Not Extended;511 Network Authentication Required;');
        Observer.Expect('404 then 500', 'Internal Server Error');
        Observer.Verify();
    end;

    // The text follows the session language; the code does not.
    [Test]
    procedure TestResponse_SetStatus_RefusedCodes_OtherLanguages()
    var
        Languages: List of [Integer];
        Language: Integer;
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        Languages.AddRange(1033, 2057, 3081, 4105, 5129, 6153, 7177, 1031, 1030, 1036);
        foreach Language in Languages do begin
            GlobalLanguage(Language);
            Observer.Observe(Format(Language, 0, 9), RefusedText(399) + ' / ' + RefusedText(425));
        end;
        GlobalLanguage(Before);
        Observer.Expect('1033', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.|InvalidValue / The value ''425'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('2057', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.|InvalidValue / The value ''425'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('3081', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.|InvalidValue / The value ''425'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('4105', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.|InvalidValue / The value ''425'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('5129', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.|InvalidValue / The value ''425'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('6153', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.|InvalidValue / The value ''425'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('7177', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.|InvalidValue / The value ''425'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('1031', 'Der Wert „399“ liegt außerhalb des zulässigen Bereichs für simulierte HTTP-Statuscodes. Weiterleitungs-Statuscodes (3**) sind nicht zulässig.|InvalidValue / Der Wert „425“ ist kein zulässiger HTTP-Statuscode.|InvalidValue');
        Observer.Expect('1030', 'Værdien "399" er uden for det tilladte interval for simulerede HTTP-statuskoder. Omdirigeringsstatuskoder (3**) er ikke tilladt.|InvalidValue / Værdien "425" er ikke en gyldig HTTP-statuskode.|InvalidValue');
        Observer.Expect('1036', 'La valeur « 399 » est en dehors de la plage autorisée pour les codes de statut HTTP simulés. Les codes de statut de redirection (3**) ne sont pas autorisés.|InvalidValue / La valeur « 425 » n’est pas un code statut HTTP valide.|InvalidValue');
        Observer.Verify();
    end;

    // Inside a report the text follows the session language too, not CurrReport.Language.
    [Test]
    procedure TestResponse_SetStatus_RefusedCodes_InsideAReport()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        Observer.Observe('1033, none', RefusedInReport(0, 418));
        Observer.Observe('1033, 1031 not valid', RefusedInReport(1031, 418));
        Observer.Observe('1033, 1031 redirect', RefusedInReport(1031, 399));
        GlobalLanguage(1031);
        Observer.Observe('1031, none', RefusedInReport(0, 418));
        Observer.Observe('1031, 1033', RefusedInReport(1033, 418));
        GlobalLanguage(Before);
        Observer.Expect('1033, none', 'The value ''418'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('1033, 1031 not valid', 'The value ''418'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('1033, 1031 redirect', 'The value ''399'' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.|InvalidValue');
        Observer.Expect('1031, none', 'Der Wert „418“ ist kein zulässiger HTTP-Statuscode.|InvalidValue');
        Observer.Expect('1031, 1033', 'Der Wert „418“ ist kein zulässiger HTTP-Statuscode.|InvalidValue');
        Observer.Verify();
    end;

    // Which session languages have a translation of the two texts. All others show the English texts. Languages with the same two texts stand in one
    // group, in the order of the ids.
    [Test]
    procedure TestResponse_SetStatus_RefusedCodes_EveryWindowsLanguage()
    var
        WindowsLanguage: Record "Windows Language";
        Groups: Dictionary of [Text, Text];
        English: Text;
        Texts: Text;
        Translated: Text;
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1033);
        English := RefusedText(399) + RefusedText(425);
        WindowsLanguage.SetCurrentKey("Language ID");
        WindowsLanguage.FindSet();
        repeat
            GlobalLanguage(WindowsLanguage."Language ID");
            Texts := RefusedText(399) + RefusedText(425);
            if Texts <> English then
                if Groups.ContainsKey(Texts) then
                    Groups.Set(Texts, Groups.Get(Texts) + '=' + Format(WindowsLanguage."Language ID", 0, 9))
                else
                    Groups.Add(Texts, Format(WindowsLanguage."Language ID", 0, 9));
        until WindowsLanguage.Next() = 0;
        GlobalLanguage(Before);
        foreach Texts in Groups.Keys() do
            Translated += Groups.Get(Texts) + ' ';
        Observer.Observe('translated', Translated);
        Observer.Expect('translated', '1026 1028=3076 1029 1030 1031=3079 1032 1034=2058=3082 1035 1036=2060=4108 1038 1039 1040=2064 1041 1042 1043=2067 1044 1045 1046 1048 1049 1050 1051 1053 1054 1055 1058 1060 1061 1062 1063 1066 2052 2055 2070 3084 9242 ');
        Observer.Verify();
    end;

    // The text follows the language that a call still running, or the running block of an asserterror, has set. After that has returned or failed, GlobalLanguage() keeps the new
    // value and the text is in the old language again.
    [Test]
    procedure TestResponse_SetStatus_RefusedCodes_LanguageSetInACalledProcedure()
    var
        Setter: Codeunit "HTTP Mock Status Language";
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1033);
        SetLanguage(1031);
        Observer.Observe('set by a procedure', Format(GlobalLanguage(), 0, 9) + ' ' + RefusedText(418));
        GlobalLanguage(1033);
        Setter.SetLanguage(1031);
        Observer.Observe('set by another codeunit', Format(GlobalLanguage(), 0, 9) + ' ' + RefusedText(418));
        GlobalLanguage(1033);
        if Codeunit.Run(Codeunit::"HTTP Mock Status Language") then;
        Observer.Observe('set by Codeunit.Run', Format(GlobalLanguage(), 0, 9) + ' ' + RefusedText(418));
        GlobalLanguage(1033);
        if TrySetLanguage(1031, false) then;
        Observer.Observe('set by a TryFunction', Format(GlobalLanguage(), 0, 9) + ' ' + RefusedText(418));
        GlobalLanguage(1033);
        if TrySetLanguage(1031, true) then;
        Observer.Observe('set by a TryFunction that fails', Format(GlobalLanguage(), 0, 9) + ' ' + RefusedText(418));
        GlobalLanguage(1033);
        asserterror SetLanguageAndFail(1031);
        Observer.Observe('set by a procedure that fails', Format(GlobalLanguage(), 0, 9) + ' ' + RefusedText(418));
        GlobalLanguage(1033);
        asserterror
        begin
            GlobalLanguage(1031);
            Error('After the language is set');
        end;
        Observer.Observe('set in an asserterror block', Format(GlobalLanguage(), 0, 9) + ' ' + RefusedText(418));
        GlobalLanguage(1031);
        asserterror
        begin
            GlobalLanguage(1033);
            Error('After the language is set');
        end;
        Observer.Observe('1031 here, then 1033 in an asserterror block', Format(GlobalLanguage(), 0, 9) + ' ' + RefusedText(418));
        GlobalLanguage(1033);
        asserterror
        begin
            GlobalLanguage(1031);
            Observer.Observe('inside the asserterror block', RefusedText(418));
            Error('After the language is set');
        end;
        GlobalLanguage(1033);
        Observer.Observe('inside the procedure that sets it', RefusedTextIn(1031, 418));
        GlobalLanguage(1031);
        Setter.SetLanguage(1033);
        Observer.Observe('1031 here, then 1033 by another codeunit', Format(GlobalLanguage(), 0, 9) + ' ' + RefusedText(418));
        asserterror SetLanguageAndFail(1033);
        Observer.Observe('1031 here, then 1033 by a procedure that fails', Format(GlobalLanguage(), 0, 9) + ' ' + RefusedText(418));
        GlobalLanguage(Before);
        Observer.Expect('set by a procedure', '1031 ' + 'The value ''418'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('set by another codeunit', '1031 ' + 'The value ''418'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('set by Codeunit.Run', '1031 ' + 'The value ''418'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('set by a TryFunction', '1031 ' + 'The value ''418'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('set by a TryFunction that fails', '1031 ' + 'The value ''418'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('set by a procedure that fails', '1031 ' + 'The value ''418'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('set in an asserterror block', '1031 ' + 'The value ''418'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('1031 here, then 1033 in an asserterror block', '1033 ' + 'Der Wert „418“ ist kein zulässiger HTTP-Statuscode.|InvalidValue');
        Observer.Expect('inside the asserterror block', 'Der Wert „418“ ist kein zulässiger HTTP-Statuscode.|InvalidValue');
        Observer.Expect('inside the procedure that sets it', 'Der Wert „418“ ist kein zulässiger HTTP-Statuscode.|InvalidValue');
        Observer.Expect('1031 here, then 1033 by another codeunit', '1033 ' + 'Der Wert „418“ ist kein zulässiger HTTP-Statuscode.|InvalidValue');
        Observer.Expect('1031 here, then 1033 by a procedure that fails', '1033 ' + 'Der Wert „418“ ist kein zulässiger HTTP-Statuscode.|InvalidValue');
        Observer.Verify();
    end;

    // This test leaves its language behind for the next one.
    [Test]
    procedure TestResponse_SetStatus_RefusedCodes_LanguageLeftSet()
    begin
        Initialize();
        GlobalLanguage(1031);
        Observer.Observe('418', RefusedText(418));
        Observer.Expect('418', 'Der Wert „418“ ist kein zulässiger HTTP-Statuscode.|InvalidValue');
        Observer.Verify();
    end;

    // The text is not in the language the test before it set.
    [Test]
    procedure TestResponse_SetStatus_RefusedCodes_LanguageSetByTheTestBefore()
    begin
        Initialize();
        Observer.Observe('418', RefusedText(418));
        GlobalLanguage(1033);
        Observer.Expect('418', 'The value ''418'' is not a valid HTTP status code.|InvalidValue');
        Observer.Verify();
    end;

    // A page background task starts in the language that GlobalLanguage() answers in the test, also when a procedure that has returned set it.
    [Test]
    procedure TestResponse_SetStatus_RefusedCodes_InsideABackgroundTask()
    var
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('1033', RefusedInTask(0));
        SetLanguage(1031);
        Observer.Observe('1031 set by a procedure', RefusedInTask(0));
        GlobalLanguage(1031);
        Observer.Observe('1031', RefusedInTask(0));
        Observer.Observe('1031, 1030 set by the task', RefusedInTask(1030));
        Observer.Observe('1031, after that task', Format(GlobalLanguage(), 0, 9) + ' ' + RefusedText(418));
        Observer.Observe('1031, the next task', RefusedInTask(0));
        GlobalLanguage(Before);
        Observer.Expect('1033', 'The value ''418'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('1031 set by a procedure', 'Der Wert „418“ ist kein zulässiger HTTP-Statuscode.|InvalidValue');
        Observer.Expect('1031', 'Der Wert „418“ ist kein zulässiger HTTP-Statuscode.|InvalidValue');
        Observer.Expect('1031, 1030 set by the task', 'Værdien "418" er ikke en gyldig HTTP-statuskode.|InvalidValue');
        Observer.Expect('1031, after that task', '1031 ' + 'Der Wert „418“ ist kein zulässiger HTTP-Statuscode.|InvalidValue');
        Observer.Expect('1031, the next task', 'Der Wert „418“ ist kein zulässiger HTTP-Statuscode.|InvalidValue');
        Observer.Verify();
    end;

    // The two texts of every translation that OtherLanguages does not assert, one id of each group of EveryWindowsLanguage.
    [Test]
    procedure TestResponse_SetStatus_RefusedCodes_EveryTranslation()
    var
        Languages: List of [Integer];
        Language: Integer;
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        Languages.AddRange(1026, 1028, 1029, 1032, 1034, 1035, 1038, 1039, 1040, 1041, 1042, 1043);
        Languages.AddRange(1044, 1045, 1046, 1048, 1049, 1050, 1051, 1053, 1054, 1055, 1058, 1060);
        Languages.AddRange(1061, 1062, 1063, 1066, 2052, 2055, 2070, 3084, 9242);
        foreach Language in Languages do begin
            GlobalLanguage(Language);
            Observer.Observe(Format(Language, 0, 9), RefusedText(399) + ' / ' + RefusedText(425));
        end;
        GlobalLanguage(Before);
        Observer.Expect('1026', 'Стойността „399“ е извън разрешения диапазон за тестови кодове за състояние на HTTP. Кодовете за състояние за пренасочване (3**) не са разрешени.|InvalidValue / Стойността „425“ не е валиден код за статус на HTTP.|InvalidValue');
        Observer.Expect('1028', '值「399」超出了模擬 HTTP 狀態代碼的允許範圍。不允許重新導向 (3**) 狀態碼。|InvalidValue / 值「425」不是有效的 HTTP 狀態代碼。|InvalidValue');
        Observer.Expect('1029', 'Hodnota „399“ je mimo povolený rozsah pro simulované stavové kódy HTTP. Stavové kódy přesměrování (3**) nejsou povoleny.|InvalidValue / Hodnota „425“ není platný stavový kód HTTP.|InvalidValue');
        Observer.Expect('1032', 'Η τιμή ''399'' είναι εκτός του επιτρεπόμενου εύρους για εικονικούς κωδικούς κατάστασης HTTP. Δεν επιτρέπονται κωδικοί κατάστασης ανακατεύθυνσης (3**).|InvalidValue / Η τιμή ''425'' δεν είναι έγκυρος κωδικός κατάστασης HTTP.|InvalidValue');
        Observer.Expect('1034', 'El valor "399" está fuera del rango permitido para códigos de estado ficticios HTTP. No se permiten códigos de estado de redireccionamiento (3**).|InvalidValue / El valor "425" no es válido para el código de estado HTTP.|InvalidValue');
        Observer.Expect('1035', 'Arvo 399 on testattujen HTTP-tilakoodien sallitun alueen ulkopuolella. Uudelleenohjauksen (3**) tilakoodeja ei sallita.|InvalidValue / Arvo 425 ei ole kelvollinen HTTP-tilakoodi.|InvalidValue');
        Observer.Expect('1038', 'A(z) „399” érték kívül esik a szimulált HTTP állapotkódok megengedett tartományán. Az átirányítási (3**) állapotkódok nem megengedettek.|InvalidValue / A(z) „425” érték érvénytelen HTTP állapotkód.|InvalidValue');
        Observer.Expect('1039', 'Gildið „399“ er utan leyfðra marka fyrir hermingu HTTP stöðukóða. Ekki er heimilt að endurvísa (3**) stöðukóðum.|InvalidValue / Gildið „425“ er ekki gildur HTTP stöðukóði.|InvalidValue');
        Observer.Expect('1040', 'Il valore "399" non è compreso nell''intervallo consentito per i codici di stato fittizi HTTP. I codici di stato di reindirizzamento (3**) non sono consentiti.|InvalidValue / Il valore "425" non è un codice di stato HTTP valido.|InvalidValue');
        Observer.Expect('1041', '値 ''399'' は疑似 HTTP 状態コードの許可された範囲外です。リダイレクト (3**) 状態コードは許可されていません。|InvalidValue / 値 ''425'' は有効な HTTP 状態コードではありません。|InvalidValue');
        Observer.Expect('1042', '''399'' 값은 모의된 HTTP 상태 코드에 허용되는 범위를 벗어납니다. 리디렉션(3**) 상태 코드는 허용되지 않습니다.|InvalidValue / ''425'' 값은 유효한 HTTP 상태 코드가 아닙니다.|InvalidValue');
        Observer.Expect('1043', 'De waarde 399 valt buiten het toegestane bereik voor nagebootste HTTP-statuscodes. Omleidingsstatuscodes (3**) zijn niet toegestaan.|InvalidValue / De waarde 425 is geen geldige HTTP-statuscode.|InvalidValue');
        Observer.Expect('1044', 'Verdien 399 er utenfor det tillatte området for falske HTTP-statuskoder. Statuskoder for omdirigering (3**) er ikke tillatt.|InvalidValue / Verdien 425 er ikke en gyldig HTTP-statuskode.|InvalidValue');
        Observer.Expect('1045', 'Wartość „399” znajduje się poza dozwolonym zakresem pozorowanych kodów stanu HTTP. Kody stanu przekierowania (3**) są niedozwolone.|InvalidValue / Wartość „425” nie jest prawidłowym kodem stanu HTTP.|InvalidValue');
        Observer.Expect('1046', 'O valor "399" está fora do intervalo permitido para códigos de status HTTP simulados. Os códigos de status de redirecionamento (3**) não são permitidos.|InvalidValue / O valor "425" não é um código de status HTTP válido.|InvalidValue');
        Observer.Expect('1048', 'Valoarea „399” este în afara intervalului permis pentru codurile de stare simulate HTTP. Codurile de stare de redirecționare (3**) nu sunt permise.|InvalidValue / Valoarea „425” nu este un cod de stare „HTTP” valid.|InvalidValue');
        Observer.Expect('1049', 'Значение "399" находится за пределами допустимого диапазона для имитированных кодов состояния HTTP. Коды состояния для перенаправления (3**) не допускаются.|InvalidValue / Значение "425" не является кодом состояния HTTP.|InvalidValue');
        Observer.Expect('1050', 'Vrijednost „399” nalazi se izvan dopuštenog raspona za lažne HTTP šifre stanja. Šifre stanja preusmjeravanja (3**) nisu dopuštene.|InvalidValue / Vrijednost „425” nije valjana HTTP šifra stanja.|InvalidValue');
        Observer.Expect('1051', 'Hodnota 399 je mimo povoleného rozsahu pre falošné kódy stavu HTTP. Kódy stavu presmerovania (3**) nie sú povolené.|InvalidValue / Hodnota 425 nie je platný kód stavu HTTP.|InvalidValue');
        Observer.Expect('1053', 'Värdet 399 ligger utanför det tillåtna intervallet för HTTP-statuskoder för testning. Omdirigeringsstatuskoder (3**) tillåts inte.|InvalidValue / Värdet 425 är inte en giltig HTTP-statuskod.|InvalidValue');
        Observer.Expect('1054', 'ค่า ''399'' อยู่นอกช่วงที่อนุญาตสำหรับรหัสสถานะ HTTP ที่ถูกจำลอง ไม่อนุญาตให้ใช้รหัสสถานะการเปลี่ยนเส้นทาง (3**)|InvalidValue / ค่า ''425'' ไม่ใช่รหัสสถานะ HTTP ที่ถูกต้อง|InvalidValue');
        Observer.Expect('1055', '"399" değeri, sahte HTTP durum kodları için izin verilen aralığın dışında. Yönlendirme (3**) durum kodlarına izin verilmiyor.|InvalidValue / "425" değeri geçerli bir HTTP durum kodu değil.|InvalidValue');
        Observer.Expect('1058', 'Значення "399" виходить за межі припустимого діапазону для імітованих кодів стану HTTP. Коди стану переспрямування (3**) не допускаються.|InvalidValue / Значення "425" не припустимий код стану HTTP.|InvalidValue');
        Observer.Expect('1060', 'Vrednost »399« je zunaj dovoljenega obsega za simulirane kode stanja HTTP. Preusmeritvene kode stanja (3**) niso dovoljene.|InvalidValue / Vrednost »425« ni veljavna koda stanja HTTP.|InvalidValue');
        Observer.Expect('1061', 'Väärtus 399 on väljaspool jäljendatud HTTP olekukoodide lubatud vahemikku. Ümbersuunamise (3**) olekukoodid pole lubatud.|InvalidValue / Väärtus 425 ei sobi HTTP olekukoodiks.|InvalidValue');
        Observer.Expect('1062', 'Vērtība 399 ir ārpus atļautā diapazona attēlotajiem HTTP statusa kodiem. Novirzīšanas (3**) statusa kodi nav atļauti.|InvalidValue / Vērtība 425 ir nederīgs HTTP statusa kods.|InvalidValue');
        Observer.Expect('1063', 'Vertė ''399'' nepatenka į leistiną netikrų HTTP būsenos kodų diapazoną. Peradresavimo (3**) būsenos kodai neleidžiami.|InvalidValue / ''425'' nėra tinkamas ''HTTP'' būsenos kodas.|InvalidValue');
        Observer.Expect('1066', 'Giá trị "399" nằm ngoài phạm vi cho phép đối với mã trạng thái bị HTTP mô phỏng. Không được phép chuyển hướng (3**) mã trạng thái.|InvalidValue / Giá trị "425" không phải mã trạng thái HTTP hợp lệ.|InvalidValue');
        Observer.Expect('2052', '值 ''399'' 超出了模拟 HTTP 状态代码允许的范围。不允许重定向(3**)状态代码。|InvalidValue / 值 ''425'' 不是有效的 HTTP 状态代码。|InvalidValue');
        Observer.Expect('2055', 'Der Wert „399“ liegt ausserhalb des zulässigen Bereichs für simulierte HTTP-Statuscodes. Weiterleitungs-Statuscodes (3**) sind nicht zulässig.|InvalidValue / Der Wert „425“ ist kein zulässiger HTTP-Statuscode.|InvalidValue');
        Observer.Expect('2070', 'O valor "399" está fora do intervalo permitido para códigos de estado HTTP simulados. Não são permitidos códigos de estado de redirecionamento (3**).|InvalidValue / O valor "425" não é um código de estado de HTTP válido.|InvalidValue');
        Observer.Expect('3084', 'La valeur « 399 » est en dehors de la plage autorisée pour les codes d’état HTTP simulés. Les codes d’état de redirection (3**) ne sont pas autorisés.|InvalidValue / La valeur « 425 » n’est pas un code état HTTP valide.|InvalidValue');
        Observer.Expect('9242', 'Vrednost „399“ je izvan dozvoljenog opsega za lažne HTTP šifre statusa. Preusmeravanje (3**) šifri statusa nije dozvoljeno.|InvalidValue / Vrednost „425“ nije važeća šifra HTTP statusa.|InvalidValue');
        Observer.Verify();
    end;

    // A language that code run by the platform has set ends with that code too.
    [Test]
    procedure TestResponse_SetStatus_RefusedCodes_LanguageSetByASubscriberOrTrigger()
    var
        TempRow: Record "HTTP Mock Status Row" temporary;
        Setter: Codeunit "HTTP Mock Status Language";
        Rep: Report "HTTP Mock Status Triggers";
        Before: Integer;
    begin
        Initialize();
        Before := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('subscriber, then the publisher', Setter.ReadAfterEvent());
        GlobalLanguage(1033);
        TempRow.Validate(Language, 1031);
        Observer.Observe('OnValidate, then the caller', Format(GlobalLanguage(), 0, 9) + ' ' + RefusedText(418));
        GlobalLanguage(1033);
        asserterror Rep.Run();
        Observer.Observe('OnPreReport, then OnAfterGetRecord', GetLastErrorText());
        GlobalLanguage(Before);
        Observer.Expect('subscriber, then the publisher', '1031 ' + 'The value ''418'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('OnValidate, then the caller', '1031 ' + 'The value ''418'' is not a valid HTTP status code.|InvalidValue');
        Observer.Expect('OnPreReport, then OnAfterGetRecord', '1031 ' + 'The value ''418'' is not a valid HTTP status code.|InvalidValue');
        Observer.Verify();
    end;

    local procedure RefusedInTask(TaskLanguage: Integer): Text
    var
        TaskPage: TestPage "HTTP Mock Status Task";
    begin
        TaskPage.OpenEdit();
        TaskPage.Language.SetValue(TaskLanguage);
        TaskPage.RunTask.Invoke();
        exit(TaskPage.Seen.Value());
    end;

    local procedure SetLanguage(NewLanguage: Integer)
    begin
        GlobalLanguage(NewLanguage);
    end;

    local procedure SetLanguageAndFail(NewLanguage: Integer)
    begin
        GlobalLanguage(NewLanguage);
        Error('After the language is set');
    end;

    [TryFunction]
    local procedure TrySetLanguage(NewLanguage: Integer; Fail: Boolean)
    begin
        GlobalLanguage(NewLanguage);
        if Fail then
            Error('After the language is set');
    end;

    local procedure RefusedTextIn(NewLanguage: Integer; Status: Integer): Text
    begin
        GlobalLanguage(NewLanguage);
        exit(RefusedText(Status));
    end;

    local procedure RefusedInReport(ReportLanguage: Integer; Status: Integer): Text
    var
        Rep: Report "HTTP Mock Status Rep";
    begin
        Rep.Prepare(ReportLanguage, Status);
        asserterror Rep.Run();
        exit(GetLastErrorText());
    end;

    [TryFunction]
    local procedure TrySetStatus(var Resp: TestHttpResponseMessage; Status: Integer)
    begin
        Resp.HttpStatusCode := Status;
    end;

    local procedure ReasonOfNewResponse(Status: Integer): Text
    var
        Resp: TestHttpResponseMessage;
    begin
        if TrySetStatus(Resp, Status) then
            exit(Format(Status) + ' ' + Resp.ReasonPhrase + ';');
    end;

    local procedure RefusedText(Status: Integer): Text
    var
        Resp: TestHttpResponseMessage;
    begin
        ClearLastError();
        if TrySetStatus(Resp, Status) then
            exit('accepted');
        exit(GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    // 'accepted' when the value is set and read back, 'not valid' or 'redirect' when the error has exactly that text and the code InvalidValue.
    local procedure SetOutcome(Status: Integer): Text
    var
        Resp: TestHttpResponseMessage;
        Value: Text;
    begin
        Value := Format(Status, 0, 9);
        ClearLastError();
        if TrySetStatus(Resp, Status) then
            if Resp.HttpStatusCode = Status then
                exit('accepted')
            else
                exit('set to ' + Format(Resp.HttpStatusCode, 0, 9));
        if GetLastErrorCode() = 'InvalidValue' then
            case GetLastErrorText() of
                'The value ''' + Value + ''' is not a valid HTTP status code.':
                    exit('not valid');
                'The value ''' + Value + ''' is outside the allowed range for mocked HTTP status codes. Redirect (3**) status codes are not permitted.':
                    exit('redirect');
            end;
        exit('other: ' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    // Observes the runs of values that give the same outcome, such as '200-208=accepted'.
    local procedure Scan(First: Integer; Last: Integer)
    var
        Status: Integer;
        RunStart: Integer;
        Outcome: Text;
        RunOutcome: Text;
        Runs: Text;
    begin
        RunStart := First;
        RunOutcome := SetOutcome(First);
        for Status := First + 1 to Last do begin
            Outcome := SetOutcome(Status);
            if Outcome <> RunOutcome then begin
                Runs += RunText(RunStart, Status - 1, RunOutcome);
                RunStart := Status;
                RunOutcome := Outcome;
            end;
        end;
        Runs += RunText(RunStart, Last, RunOutcome);
        Observer.Observe(Format(First, 0, 9) + '..' + Format(Last, 0, 9), Runs);
    end;

    local procedure RunText(First: Integer; Last: Integer; Outcome: Text): Text
    begin
        exit(Format(First, 0, 9) + '..' + Format(Last, 0, 9) + '=' + Outcome + ' ');
    end;

    local procedure Describe(var Resp: TestHttpResponseMessage): Text
    begin
        exit('status=' + Format(Resp.HttpStatusCode) + ' reason=[' + Resp.ReasonPhrase + '] success=' + Format(Resp.IsSuccessfulRequest));
    end;

    local procedure Initialize()
    begin
        Observer.Discard();
    end;
}
