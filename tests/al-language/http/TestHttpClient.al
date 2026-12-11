// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/httpclient/httpclient-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none
// BC versions: 27.5+
//
// CLAIM: outbound HTTP is allowed from AL in BC Cloud. HttpClient.Get does not throw
// for a reachable endpoint -- it was previously assumed (wrongly) to be out-of-scope
// and tested as a throwing call; the real Cloud sandbox lets it through.
//
// No outbound-connection approval prompt (StrMenu Allow Always/Allow Once/Block Always/Block Once) appears: a
// Windows container never shows it (bc-linux 05752c9, #165), and the Windows nightly ran the HttpClient tests of
// LtDaSendFailure.al on BC 28.5 and 29.0 without a StrMenuHandler. The test therefore binds no handler: a prompt
// would surface as "Unhandled UI" and fail it. (Earlier bc-linux images showed the prompt; this test bound an
// Allow Once handler then, which bc-linux bcc60c1c reports as "UI handlers were not executed".)
// Correction (bc-linux #268): a Windows sandbox container does show the outbound-request approval prompt (Windows nightly, BC 28.4 sandbox);
//   the 'never shows it' finding came from an onprem tier. Under LT_HELD_BCLINUX_HTTP_PROMPT (the Windows nightly on sandbox artifacts) the tests
//   that send a real request bind an Allow Once StrMenuHandler; the asserted values are the Allow Once values the Linux image produced when it
//   answered the prompt itself (bc-linux patch 43). Linux CI defines the symbol once the bc-linux pin is past the change that turned patch 43 off.

codeunit 60874 "Test HttpClient"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
#if LT_HELD_BCLINUX_HTTP_PROMPT
    [HandlerFunctions('ApprovalPromptAllowOnce')]
#endif
    procedure HttpClient_Get_ValidUrl_ReturnsSuccessResponse()
    var
        Client: HttpClient;
        Resp: HttpResponseMessage;
    begin
        Client.Get('http://example.com', Resp);

        Assert.IsTrue(Resp.IsSuccessStatusCode(), 'HttpClient.Get must succeed against a reachable URL in Cloud');
    end;
#if LT_HELD_BCLINUX_HTTP_PROMPT
    // The tier asks the outbound-request approval prompt (a Windows sandbox does; see LtDaSendFailure.al). Allow Once sends the request.
    [StrMenuHandler]
    procedure ApprovalPromptAllowOnce(Options: Text[1024]; var Choice: Integer; Instruction: Text[1024])
    begin
        Choice := 2;
    end;
#endif
}
