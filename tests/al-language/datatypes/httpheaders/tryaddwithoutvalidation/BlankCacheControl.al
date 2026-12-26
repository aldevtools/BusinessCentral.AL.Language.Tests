// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/httpheaders/httpheaders-tryaddwithoutvalidation-string-string-method
// Scope: in-scope. Cache-Control values without a directive (empty, blank, comma) as Text and SecretText, what later values
//   do with them, where a header given again is listed, and a SecretText name that has no header. No network call is made and
//   no SecretText is read back.
// Fixtures used: Probe Observer (69160)
// Probe: al-runtime-rs issue 10453. Every literal asserted below is what a standalone extension measured on BC 28.5; 27.5 and 29.0 by corpus CI.

codeunit 96904 "LT Hdr Blank Cache Control"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure BlankValueTriedIsKeptAsWritten()
    begin
        Cell_T_try_empty();
        Cell_T_try_blank();
        Cell_T_try_comma();
        Cell_S_try_empty();
        Cell_S_try_blank();
        Cell_S_try_comma();
        Observer.Verify();
    end;

    [Test]
    procedure BlankValueAddedMakesNoHeader()
    begin
        Cell_T_add_empty();
        Cell_T_add_blank();
        Cell_T_add_comma();
        Cell_S_add_empty();
        Cell_S_add_blank();
        Cell_S_add_comma();
        Observer.Verify();
    end;

    [Test]
    procedure DirectivesAfterABlankValueAreASecondValue()
    begin
        Cell_TT_try_then_try_ab();
        Cell_TT_try_then_try_ns();
        Cell_TT_try_then_add_ns();
        Cell_TT_try_then_try_empty();
        Cell_TT_try_then_add_empty();
        Cell_TS_try_then_try_ab();
        Cell_TS_try_then_try_ns();
        Cell_TS_try_then_add_ns();
        Cell_TS_try_then_try_empty();
        Cell_TS_try_then_add_empty();
        Cell_ST_try_then_try_ab();
        Cell_ST_try_then_try_ns();
        Cell_ST_try_then_add_ns();
        Cell_ST_try_then_try_empty();
        Cell_ST_try_then_add_empty();
        Cell_SS_try_then_try_ab();
        Cell_SS_try_then_try_ns();
        Cell_SS_try_then_add_ns();
        Cell_SS_try_then_try_empty();
        Cell_SS_try_then_add_empty();
        Cell_B_blank_two();
        Cell_B_blank_two_add();
        Cell_B_blank_space();
        Cell_B_space_value();
        Cell_B_comma_value();
        Observer.Verify();
    end;

    [Test]
    procedure DirectiveGivenAgainKeepsThePlace()
    begin
        Cell_D_try_value_X_try();
        Cell_D_try_value_X_trySecret();
        Cell_D_try_value_X_add();
        Cell_D_add_value_X_try();
        Cell_D_add_value_X_trySecret();
        Cell_D_add_value_X_add();
        Observer.Verify();
    end;

    [Test]
    procedure BlankValueAfterADirectiveAddsNothing()
    begin
        Cell_TT_value_then_empty();
        Cell_TS_value_then_empty();
        Cell_ST_value_then_empty();
        Cell_SS_value_then_empty();
        Cell_V_value_X_try_emptysecret();
        Cell_V_value_X_try_empty();
        Cell_V_value_X_add_emptysecret();
        Cell_V_value_X_add_empty();
        Observer.Verify();
    end;

    [Test]
    procedure NameAddedAsSecretWithoutAHeader()
    begin
        Cell_M_mark_X_try();
        Cell_M_mark_X_try_secret();
        Cell_M_mark_X_try_empty();
        Cell_M_mark_X_try_emptysecret();
        Cell_M_mark_X_add();
        Cell_M_mark_X_add_secret();
        Cell_M_mark_X_add_empty();
        Cell_M_mark_X_add_emptysecret();
        Observer.Verify();
    end;

    [Test]
    procedure ValueAfterTheLastCookieIsListedLast()
    begin
        Cell_K_add_text();
        Cell_K_add_secret();
        Cell_K_try_secret();
        Observer.Verify();
    end;

    local procedure Cell_T_try_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        H.Add('X-A', '1');
        Observer.Observe('T_try_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('T_try_empty', ' ok keys=Cache-Control,X-A, c=true cs=false gv=1:[] gsv=no');
    end;

    local procedure Cell_T_try_blank()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ' '));
        H.Add('X-A', '1');
        Observer.Observe('T_try_blank', T + State(H, 'Cache-Control'));
        Observer.Expect('T_try_blank', ' ok keys=Cache-Control,X-A, c=true cs=false gv=1:[ ] gsv=no');
    end;

    local procedure Cell_T_try_comma()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ','));
        H.Add('X-A', '1');
        Observer.Observe('T_try_comma', T + State(H, 'Cache-Control'));
        Observer.Expect('T_try_comma', ' ok keys=Cache-Control,X-A, c=true cs=false gv=1:[,] gsv=no');
    end;

    local procedure Cell_S_try_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        H.Add('X-A', '1');
        Observer.Observe('S_try_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('S_try_empty', ' ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_S_try_blank()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec(' ')));
        H.Add('X-A', '1');
        Observer.Observe('S_try_blank', T + State(H, 'Cache-Control'));
        Observer.Expect('S_try_blank', ' ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_S_try_comma()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec(',')));
        H.Add('X-A', '1');
        Observer.Observe('S_try_comma', T + State(H, 'Cache-Control'));
        Observer.Expect('S_try_comma', ' ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_T_add_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', '');
        H.Add('X-A', '1');
        Observer.Observe('T_add_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('T_add_empty', ' keys=X-A, c=false cs=false gv=no gsv=no');
    end;

    local procedure Cell_T_add_blank()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', ' ');
        H.Add('X-A', '1');
        Observer.Observe('T_add_blank', T + State(H, 'Cache-Control'));
        Observer.Expect('T_add_blank', ' keys=X-A, c=false cs=false gv=no gsv=no');
    end;

    local procedure Cell_T_add_comma()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', ',');
        H.Add('X-A', '1');
        Observer.Observe('T_add_comma', T + State(H, 'Cache-Control'));
        Observer.Expect('T_add_comma', ' keys=X-A, c=false cs=false gv=no gsv=no');
    end;

    local procedure Cell_S_add_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', Sec(''));
        H.Add('X-A', '1');
        Observer.Observe('S_add_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('S_add_empty', ' keys=X-A, c=false cs=true gv=no gsv=no');
    end;

    local procedure Cell_S_add_blank()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', Sec(' '));
        H.Add('X-A', '1');
        Observer.Observe('S_add_blank', T + State(H, 'Cache-Control'));
        Observer.Expect('S_add_blank', ' keys=X-A, c=false cs=true gv=no gsv=no');
    end;

    local procedure Cell_S_add_comma()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', Sec(','));
        H.Add('X-A', '1');
        Observer.Observe('S_add_comma', T + State(H, 'Cache-Control'));
        Observer.Expect('S_add_comma', ' keys=X-A, c=false cs=true gv=no gsv=no');
    end;

    local procedure Cell_TT_try_then_try_ab()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', 'a b'));
        Observer.Observe('TT_try_then_try_ab', T + State(H, 'Cache-Control'));
        Observer.Expect('TT_try_then_try_ab', ' ok ok keys=Cache-Control,X-A, c=true cs=false gv=2:[][a b] gsv=no');
    end;

    local procedure Cell_TT_try_then_try_ns()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-store'));
        Observer.Observe('TT_try_then_try_ns', T + State(H, 'Cache-Control'));
        Observer.Expect('TT_try_then_try_ns', ' ok ok keys=Cache-Control,X-A, c=true cs=false gv=2:[][no-store] gsv=no');
    end;

    local procedure Cell_TT_try_then_add_ns()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        H.Add('X-A', '1');
        H.Add('Cache-Control', 'no-store');
        Observer.Observe('TT_try_then_add_ns', T + State(H, 'Cache-Control'));
        Observer.Expect('TT_try_then_add_ns', ' ok keys=Cache-Control,X-A, c=true cs=false gv=2:[][no-store] gsv=no');
    end;

    local procedure Cell_TT_try_then_try_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        Observer.Observe('TT_try_then_try_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('TT_try_then_try_empty', ' ok ok keys=Cache-Control,X-A, c=true cs=false gv=1:[] gsv=no');
    end;

    local procedure Cell_TT_try_then_add_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        H.Add('X-A', '1');
        H.Add('Cache-Control', '');
        Observer.Observe('TT_try_then_add_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('TT_try_then_add_empty', ' ok keys=Cache-Control,X-A, c=true cs=false gv=1:[] gsv=no');
    end;

    local procedure Cell_TS_try_then_try_ab()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('a b')));
        Observer.Observe('TS_try_then_try_ab', T + State(H, 'Cache-Control'));
        Observer.Expect('TS_try_then_try_ab', ' ok ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=2');
    end;

    local procedure Cell_TS_try_then_try_ns()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('no-store')));
        Observer.Observe('TS_try_then_try_ns', T + State(H, 'Cache-Control'));
        Observer.Expect('TS_try_then_try_ns', ' ok ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=2');
    end;

    local procedure Cell_TS_try_then_add_ns()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        H.Add('X-A', '1');
        H.Add('Cache-Control', Sec('no-store'));
        Observer.Observe('TS_try_then_add_ns', T + State(H, 'Cache-Control'));
        Observer.Expect('TS_try_then_add_ns', ' ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=2');
    end;

    local procedure Cell_TS_try_then_try_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        Observer.Observe('TS_try_then_try_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('TS_try_then_try_empty', ' ok ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_TS_try_then_add_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        H.Add('X-A', '1');
        H.Add('Cache-Control', Sec(''));
        Observer.Observe('TS_try_then_add_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('TS_try_then_add_empty', ' ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_ST_try_then_try_ab()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', 'a b'));
        Observer.Observe('ST_try_then_try_ab', T + State(H, 'Cache-Control'));
        Observer.Expect('ST_try_then_try_ab', ' ok ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=2');
    end;

    local procedure Cell_ST_try_then_try_ns()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-store'));
        Observer.Observe('ST_try_then_try_ns', T + State(H, 'Cache-Control'));
        Observer.Expect('ST_try_then_try_ns', ' ok ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=2');
    end;

    local procedure Cell_ST_try_then_add_ns()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        H.Add('X-A', '1');
        H.Add('Cache-Control', 'no-store');
        Observer.Observe('ST_try_then_add_ns', T + State(H, 'Cache-Control'));
        Observer.Expect('ST_try_then_add_ns', ' ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=2');
    end;

    local procedure Cell_ST_try_then_try_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        Observer.Observe('ST_try_then_try_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('ST_try_then_try_empty', ' ok ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_ST_try_then_add_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        H.Add('X-A', '1');
        H.Add('Cache-Control', '');
        Observer.Observe('ST_try_then_add_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('ST_try_then_add_empty', ' ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_SS_try_then_try_ab()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('a b')));
        Observer.Observe('SS_try_then_try_ab', T + State(H, 'Cache-Control'));
        Observer.Expect('SS_try_then_try_ab', ' ok ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=2');
    end;

    local procedure Cell_SS_try_then_try_ns()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('no-store')));
        Observer.Observe('SS_try_then_try_ns', T + State(H, 'Cache-Control'));
        Observer.Expect('SS_try_then_try_ns', ' ok ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=2');
    end;

    local procedure Cell_SS_try_then_add_ns()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        H.Add('X-A', '1');
        H.Add('Cache-Control', Sec('no-store'));
        Observer.Observe('SS_try_then_add_ns', T + State(H, 'Cache-Control'));
        Observer.Expect('SS_try_then_add_ns', ' ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=2');
    end;

    local procedure Cell_SS_try_then_try_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        Observer.Observe('SS_try_then_try_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('SS_try_then_try_empty', ' ok ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_SS_try_then_add_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        H.Add('X-A', '1');
        H.Add('Cache-Control', Sec(''));
        Observer.Observe('SS_try_then_add_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('SS_try_then_add_empty', ' ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_B_blank_two()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-cache'));
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-store'));
        Observer.Observe('B_blank_two', T + State(H, 'Cache-Control'));
        Observer.Expect('B_blank_two', ' ok ok ok keys=Cache-Control,X-A, c=true cs=false gv=2:[][no-store, no-cache] gsv=no');
    end;

    local procedure Cell_B_blank_two_add()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        H.Add('X-A', '1');
        H.Add('Cache-Control', 'no-cache');
        H.Add('Cache-Control', 'no-store');
        Observer.Observe('B_blank_two_add', T + State(H, 'Cache-Control'));
        Observer.Expect('B_blank_two_add', ' ok keys=Cache-Control,X-A, c=true cs=false gv=2:[][no-store, no-cache] gsv=no');
    end;

    local procedure Cell_B_blank_space()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', ' '));
        Observer.Observe('B_blank_space', T + State(H, 'Cache-Control'));
        Observer.Expect('B_blank_space', ' ok ok keys=Cache-Control,X-A, c=true cs=false gv=1:[] gsv=no');
    end;

    local procedure Cell_B_space_value()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ' '));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-store'));
        Observer.Observe('B_space_value', T + State(H, 'Cache-Control'));
        Observer.Expect('B_space_value', ' ok ok keys=Cache-Control,X-A, c=true cs=false gv=2:[ ][no-store] gsv=no');
    end;

    local procedure Cell_B_comma_value()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', ','));
        H.Add('X-A', '1');
        H.Add('Cache-Control', 'no-store');
        Observer.Observe('B_comma_value', T + State(H, 'Cache-Control'));
        Observer.Expect('B_comma_value', ' ok keys=Cache-Control,X-A, c=true cs=false gv=2:[,][no-store] gsv=no');
    end;

    local procedure Cell_D_try_value_X_try()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-cache'));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-store'));
        Observer.Observe('D_try_value_X_try', T + State(H, 'Cache-Control'));
        Observer.Expect('D_try_value_X_try', ' ok ok keys=Cache-Control,X-A, c=true cs=false gv=1:[no-store, no-cache] gsv=no');
    end;

    local procedure Cell_D_try_value_X_trySecret()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-cache'));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('no-store')));
        Observer.Observe('D_try_value_X_trySecret', T + State(H, 'Cache-Control'));
        Observer.Expect('D_try_value_X_trySecret', ' ok ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_D_try_value_X_add()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-cache'));
        H.Add('X-A', '1');
        H.Add('Cache-Control', 'no-store');
        Observer.Observe('D_try_value_X_add', T + State(H, 'Cache-Control'));
        Observer.Expect('D_try_value_X_add', ' ok keys=Cache-Control,X-A, c=true cs=false gv=1:[no-store, no-cache] gsv=no');
    end;

    local procedure Cell_D_add_value_X_try()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', 'no-cache');
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-store'));
        Observer.Observe('D_add_value_X_try', T + State(H, 'Cache-Control'));
        Observer.Expect('D_add_value_X_try', ' ok keys=Cache-Control,X-A, c=true cs=false gv=1:[no-store, no-cache] gsv=no');
    end;

    local procedure Cell_D_add_value_X_trySecret()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', 'no-cache');
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('no-store')));
        Observer.Observe('D_add_value_X_trySecret', T + State(H, 'Cache-Control'));
        Observer.Expect('D_add_value_X_trySecret', ' ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_D_add_value_X_add()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', 'no-cache');
        H.Add('X-A', '1');
        H.Add('Cache-Control', 'no-store');
        Observer.Observe('D_add_value_X_add', T + State(H, 'Cache-Control'));
        Observer.Expect('D_add_value_X_add', ' keys=Cache-Control,X-A, c=true cs=false gv=1:[no-store, no-cache] gsv=no');
    end;

    local procedure Cell_TT_value_then_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-cache'));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        Observer.Observe('TT_value_then_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('TT_value_then_empty', ' ok ok keys=Cache-Control,X-A, c=true cs=false gv=1:[no-cache] gsv=no');
    end;

    local procedure Cell_TS_value_then_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-cache'));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        Observer.Observe('TS_value_then_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('TS_value_then_empty', ' ok ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_ST_value_then_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('no-cache')));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        Observer.Observe('ST_value_then_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('ST_value_then_empty', ' ok ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_SS_value_then_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('no-cache')));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        Observer.Observe('SS_value_then_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('SS_value_then_empty', ' ok ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_V_value_X_try_emptysecret()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-cache'));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        Observer.Observe('V_value_X_try_emptysecret', T + State(H, 'Cache-Control'));
        Observer.Expect('V_value_X_try_emptysecret', ' ok ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_V_value_X_try_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-cache'));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        Observer.Observe('V_value_X_try_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('V_value_X_try_empty', ' ok ok keys=Cache-Control,X-A, c=true cs=false gv=1:[no-cache] gsv=no');
    end;

    local procedure Cell_V_value_X_add_emptysecret()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-cache'));
        H.Add('X-A', '1');
        H.Add('Cache-Control', Sec(''));
        Observer.Observe('V_value_X_add_emptysecret', T + State(H, 'Cache-Control'));
        Observer.Expect('V_value_X_add_emptysecret', ' ok keys=Cache-Control,X-A, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_V_value_X_add_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-cache'));
        H.Add('X-A', '1');
        H.Add('Cache-Control', '');
        Observer.Observe('V_value_X_add_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('V_value_X_add_empty', ' ok keys=Cache-Control,X-A, c=true cs=false gv=1:[no-cache] gsv=no');
    end;

    local procedure Cell_M_mark_X_try()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', Sec(''));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', 'no-store'));
        Observer.Observe('M_mark_X_try', T + State(H, 'Cache-Control'));
        Observer.Expect('M_mark_X_try', ' ok keys=X-A,Cache-Control, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_M_mark_X_try_secret()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', Sec(''));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('no-store')));
        Observer.Observe('M_mark_X_try_secret', T + State(H, 'Cache-Control'));
        Observer.Expect('M_mark_X_try_secret', ' ok keys=X-A,Cache-Control, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_M_mark_X_try_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', Sec(''));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', ''));
        Observer.Observe('M_mark_X_try_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('M_mark_X_try_empty', ' ok keys=X-A,Cache-Control, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_M_mark_X_try_emptysecret()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', Sec(''));
        H.Add('X-A', '1');
        B(T, H.TryAddWithoutValidation('Cache-Control', Sec('')));
        Observer.Observe('M_mark_X_try_emptysecret', T + State(H, 'Cache-Control'));
        Observer.Expect('M_mark_X_try_emptysecret', ' ok keys=X-A,Cache-Control, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_M_mark_X_add()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', Sec(''));
        H.Add('X-A', '1');
        H.Add('Cache-Control', 'no-store');
        Observer.Observe('M_mark_X_add', T + State(H, 'Cache-Control'));
        Observer.Expect('M_mark_X_add', ' keys=X-A,Cache-Control, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_M_mark_X_add_secret()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', Sec(''));
        H.Add('X-A', '1');
        H.Add('Cache-Control', Sec('no-store'));
        Observer.Observe('M_mark_X_add_secret', T + State(H, 'Cache-Control'));
        Observer.Expect('M_mark_X_add_secret', ' keys=X-A,Cache-Control, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_M_mark_X_add_empty()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', Sec(''));
        H.Add('X-A', '1');
        H.Add('Cache-Control', '');
        Observer.Observe('M_mark_X_add_empty', T + State(H, 'Cache-Control'));
        Observer.Expect('M_mark_X_add_empty', ' keys=X-A, c=false cs=true gv=no gsv=no');
    end;

    local procedure Cell_M_mark_X_add_emptysecret()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cache-Control', Sec(''));
        H.Add('X-A', '1');
        H.Add('Cache-Control', Sec(''));
        Observer.Observe('M_mark_X_add_emptysecret', T + State(H, 'Cache-Control'));
        Observer.Expect('M_mark_X_add_emptysecret', ' keys=X-A, c=false cs=true gv=no gsv=no');
    end;

    local procedure Cell_K_add_text()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cookie', Sec('a=1'));
        H.Add('X-A', '1');
        B(T, Request.RemoveCookie('a'));
        H.Add('X-B', '2');
        H.Add('Cookie', 'b=2');
        Observer.Observe('K_add_text', T + State(H, 'Cookie'));
        Observer.Expect('K_add_text', ' ok keys=X-A,X-B,Cookie, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_K_add_secret()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cookie', Sec('a=1'));
        H.Add('X-A', '1');
        B(T, Request.RemoveCookie('a'));
        H.Add('X-B', '2');
        H.Add('Cookie', Sec('b=2'));
        Observer.Observe('K_add_secret', T + State(H, 'Cookie'));
        Observer.Expect('K_add_secret', ' ok keys=X-A,X-B,Cookie, c=false cs=true gv=no gsv=1');
    end;

    local procedure Cell_K_try_secret()
    var
        Request: HttpRequestMessage;
        H: HttpHeaders;
        T: Text;
    begin
        Request.GetHeaders(H);
        H.Add('Cookie', Sec('a=1'));
        H.Add('X-A', '1');
        B(T, Request.RemoveCookie('a'));
        H.Add('X-B', '2');
        B(T, H.TryAddWithoutValidation('Cookie', Sec('b=2')));
        Observer.Observe('K_try_secret', T + State(H, 'Cookie'));
        Observer.Expect('K_try_secret', ' ok ok keys=X-A,X-B,Cookie, c=false cs=true gv=no gsv=1');
    end;

    local procedure Sec(Value: Text): SecretText
    var
        Result: SecretText;
    begin
        Result := Value;
        exit(Result);
    end;

    local procedure B(var T: Text; V: Boolean)
    begin
        if V then
            T += ' ok'
        else
            T += ' no';
    end;

    local procedure State(var H: HttpHeaders; Name: Text): Text
    var
        Values: List of [Text];
        SecretValues: List of [SecretText];
        N: Text;
        R: Text;
    begin
        foreach N in H.Keys() do
            R += N + ',';
        R := ' keys=' + R + ' c=' + Format(H.Contains(Name), 0, 9) + ' cs=' + Format(H.ContainsSecret(Name), 0, 9);
        if H.GetValues(Name, Values) then begin
            R += ' gv=' + Format(Values.Count()) + ':';
            foreach N in Values do
                R += '[' + N + ']';
        end else
            R += ' gv=no';
        if H.GetSecretValues(Name, SecretValues) then
            R += ' gsv=' + Format(SecretValues.Count())
        else
            R += ' gsv=no';
        exit(R);
    end;
}
