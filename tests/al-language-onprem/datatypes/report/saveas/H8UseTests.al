// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/reportinstance/reportinstance-saveashtml-method
// Scope: in-scope (OnPrem only: SaveAsHtml is Scope = OnPrem)
// Fixtures used: H8UseFixtures.al, H8UseLogs.al, Assert
// Probe (al-runner issue 8074): what SaveAsHtml to a file and the Language property do to a report variable that is
// new, that was run, whose OnInitReport quit, or whose OnInitReport raised. BC versions: 27 - 29. Observed on
// BC 28.5 with a standalone app. The letters of a sequence are listed at codeunit "H8 Use Run".
// Not measured: SaveAsHtml on a ProcessingOnly report; Language on the reports with a request page; SaveAsHtml that
// writes a file (no report here has a Word layout); RunModal and RunRequestPage in these sequences; BC 27 and 29
// (corpus CI runs them).

codeunit 98988 "H8 Use Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Uses: Codeunit "H8 Use Run";

    local procedure Check(Kind: Code[1]; Seq: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Uses.Go(Kind, Seq), Kind + ' ' + Seq);
    end;

    // The use writes a row before it can fail, so it runs outside a TryFunction and its error leaves the test's call.
    local procedure CheckRaises(Kind: Code[1]; Seq: Text; Expected: Text)
    begin
        asserterror Uses.Go(Kind, Seq);
        Assert.AreEqual(Expected, Uses.ErrorName(), Kind + ' ' + Seq);
    end;

    // SaveAsHtml on a new variable, OnInitReport returns: the layout error, and the variable counts as run.
    [Test]
    procedure HtmlFile_NewVariable_Rdlc()
    begin
        Check('R', '0h0e', 'h:;i;!U;w0;e:;!R;w0;');
        Check('R', '0H0e', 'H:;i;=F!U;w0;e:;!R;w0;');
        Check('R', '0h0h0e', 'h:;i;!U;w0;h:;!R;w0;e:;!R;w0;');
        Check('R', '0H0H0e', 'H:;i;=F!U;w0;H:;=F!R;w0;e:;!R;w0;');
    end;

    [Test]
    procedure HtmlFile_NewVariable_RdlcPage()
    begin
        Check('Q', '0h0e', 'h:;i;!U;w0;e:;!R;w0;');
    end;

    [Test]
    procedure HtmlFile_NewVariable_NoLayout()
    begin
        Check('N', '0h0e', 'h:;i;!N;w0;e:;!R;w0;');
        Check('N', '0H0e', 'H:;i;=F!N;w0;e:;!R;w0;');
        Check('N', '0h0h0e', 'h:;i;!N;w0;h:;!R;w0;e:;!R;w0;');
    end;

    // SaveAsHtml after a use that ran the report: already run.
    [Test]
    procedure HtmlFile_AfterRun_Rdlc()
    begin
        Check('R', '0x0h0e', 'x:;i;p;w0;h:;!R;w0;e:;!R;w0;');
        Check('R', '0e0h0e', 'e:;i;p;w0;h:;!R;w0;e:;!R;w0;');
        Check('R', '0x3h0e', 'x:;i;p;w0;h:;!R;w0;e:;!R;w0;');
    end;

    [Test]
    procedure HtmlFile_AfterRun_RdlcPage()
    begin
        Check('Q', '0x0h0e', 'x:;i;p;w0;h:;!R;w0;e:;!R;w0;');
    end;

    [Test]
    procedure HtmlFile_AfterRun_NoLayout()
    begin
        Check('N', '0e0h0e', 'e:;i;!N;w0;h:;!R;w0;e:;!R;w0;');
    end;

    // OnInitReport quit (at the save or at an earlier use): SaveAsHtml does nothing, no layout error, and the
    // variable counts as run.
    [Test]
    procedure HtmlFile_AfterQuit_Rdlc()
    begin
        Check('R', '3h0e', 'h:;i;w0;e:;!R;w0;');
        Check('R', '3H0e', 'H:;i;=F;w0;e:;!R;w0;');
        Check('R', '3t0h0h0e', 't:;i;w0;h:;w0;h:;!R;w0;e:;!R;w0;');
        Check('R', '3t0H0e', 't:;i;w0;H:;=F;w0;e:;!R;w0;');
        Check('R', '3e0h0h0e', 'e:;i;w0;h:;!R;w0;h:;!R;w0;e:;!R;w0;');
        Check('R', '3e0H0e', 'e:;i;w0;H:;=F!R;w0;e:;!R;w0;');
        Check('R', '3t0h0r', 't:;i;w0;h:;w0;r:;!R;w0;');
        Check('R', '3t0h0x', 't:;i;w0;h:;w0;x:;!R;w0;');
    end;

    [Test]
    procedure HtmlFile_AfterQuit_RdlcPage()
    begin
        Check('Q', '3h0e', 'h:;i;w0;e:;!R;w0;');
        Check('Q', '3t0h0h0e', 't:;i;w0;h:;w0;h:;!R;w0;e:;!R;w0;');
        Check('Q', '3t0H0e', 't:;i;w0;H:;=F;w0;e:;!R;w0;');
    end;

    [Test]
    procedure HtmlFile_AfterQuit_NoLayout()
    begin
        Check('N', '3h0e', 'h:;i;w0;e:;!R;w0;');
        Check('N', '3H0e', 'H:;i;=F;w0;e:;!R;w0;');
        Check('N', '3t0h0h0e', 't:;i;w0;h:;w0;h:;!R;w0;e:;!R;w0;');
        Check('N', '3t0H0e', 't:;i;w0;H:;=F;w0;e:;!R;w0;');
        Check('N', '3e0h0h0e', 'e:;i;w0;h:;!R;w0;h:;!R;w0;e:;!R;w0;');
    end;

    // OnInitReport raised: the variable is still new, so the next SaveAsHtml runs OnInitReport again.
    [Test]
    procedure HtmlFile_AfterRaise_Rdlc()
    begin
        Check('R', '1h0h0e', 'h:;i;!B;w0;h:;i;!U;w0;e:;!R;w0;');
        Check('R', '1t0h0e', 't:;i;!B;w0;h:;i;!U;w0;e:;!R;w0;');
        Check('R', '1t0H0e', 't:;i;!B;w0;H:;i;=F!U;w0;e:;!R;w0;');
        Check('R', '1t3h0e', 't:;i;!B;w0;h:;i;w0;e:;!R;w0;');
        Check('R', '1t3H0e', 't:;i;!B;w0;H:;i;=F!B;w0;e:;!R;w0;');
        Check('R', '1t1h0e', 't:;i;!B;w0;h:;i;!B;w0;e:;i;p;w0;');
        Check('R', '1x0h0e', 'x:;i;!B;w0;h:;i;!U;w0;e:;!R;w0;');
        Check('R', '1x3h0e', 'x:;i;!B;w0;h:;i;w0;e:;!R;w0;');
        Check('R', '1t0h0r', 't:;i;!B;w0;h:;i;!U;w0;r:;!R;w0;');
        Check('R', '1t0h0x', 't:;i;!B;w0;h:;i;!U;w0;x:;!R;w0;');
    end;

    [Test]
    procedure HtmlFile_AfterRaise_RdlcPage()
    begin
        Check('Q', '1t0h0e', 't:;i;!B;w0;h:;i;!U;w0;e:;!R;w0;');
    end;

    [Test]
    procedure HtmlFile_AfterRaise_NoLayout()
    begin
        Check('N', '1h0h0e', 'h:;i;!B;w0;h:;i;!N;w0;e:;!R;w0;');
        Check('N', '1t0h0e', 't:;i;!B;w0;h:;i;!N;w0;e:;!R;w0;');
        Check('N', '1t0H0e', 't:;i;!B;w0;H:;i;=F!N;w0;e:;!R;w0;');
        Check('N', '1t3h0e', 't:;i;!B;w0;h:;i;w0;e:;!R;w0;');
        Check('N', '1x0h0e', 'x:;i;!B;w0;h:;i;!N;w0;e:;!R;w0;');
    end;

    // Language read as the first use runs OnInitReport; the next use does not run it again.
    [Test]
    procedure Language_ReadFirst_ProcessingOnly()
    begin
        Check('P', '0grg', 'g:;i;=-1;w0;r:;p;w0;g:;i;=-1;w0;');
        Check('P', '0geg', 'g:;i;=-1;w0;e:;p;w0;g:;=-1;w0;');
        Check('P', '0gxg', 'g:;i;=-1;w0;x:;!PO;w0;g:;=-1;w0;');
        Check('P', '4grg', 'g:;i;=-1;w1;r:;p;w1;g:;i;=-1;w2;');
    end;

    [Test]
    procedure Language_ReadFirst_Rdlc()
    begin
        Check('R', '0grg', 'g:;i;=-1;w0;r:;p;w0;g:;i;=-1;w0;');
        Check('R', '4grg', 'g:;i;=-1;w1;r:;p;w1;g:;i;=-1;w2;');
    end;

    // Language set as the first use runs OnInitReport too, and the value stays until Run.
    [Test]
    procedure Language_SetFirst_ProcessingOnly()
    begin
        Check('P', '0srg', 's:;i;w0;r:;p;w0;g:;i;=-1;w0;');
        Check('P', '0seg', 's:;i;w0;e:;p;w0;g:;=1031;w0;');
        Check('P', '0sxg', 's:;i;w0;x:;!PO;w0;g:;=1031;w0;');
        Check('P', '0sug', 's:;i;w0;u:;=F!PO;w0;g:;=1031;w0;');
        Check('P', '4srg', 's:;i;w1;r:;p;w1;g:;i;=-1;w2;');
        Check('P', '4seg', 's:;i;w1;e:;p;w1;g:;=1031;w1;');
        CheckRaises('P', '4sxg', '!PO');
    end;

    [Test]
    procedure Language_SetFirst_Rdlc()
    begin
        Check('R', '0srg', 's:;i;w0;r:;p;w0;g:;i;=-1;w0;');
        Check('R', '0seg', 's:;i;w0;e:;p;w0;g:;=1031;w0;');
        Check('R', '0sxg', 's:;i;w0;x:;p;w0;g:;=1031;w0;');
        Check('R', '4srg', 's:;i;w1;r:;p;w1;g:;i;=-1;w2;');
        Check('R', '4seg', 's:;i;w1;e:;p;w1;g:;=1031;w1;');
        Check('R', '4sxg', 's:;i;w1;x:;p;w1;g:;=1031;w1;');
    end;

    // OnInitReport quit at a Language use: the next use does nothing (a ProcessingOnly report still refuses the
    // file save).
    [Test]
    procedure Language_Quit_ProcessingOnly()
    begin
        Check('P', '3grg', 'g:;i;=-1;w0;r:;w0;g:;i;=-1;w0;');
        Check('P', '3geg', 'g:;i;=-1;w0;e:;w0;g:;=-1;w0;');
        Check('P', '3gxg', 'g:;i;=-1;w0;x:;!PO;w0;g:;=-1;w0;');
        Check('P', '3gug', 'g:;i;=-1;w0;u:;=F!PO;w0;g:;=-1;w0;');
        Check('P', '3srg', 's:;i;w0;r:;w0;g:;i;=-1;w0;');
        Check('P', '3seg', 's:;i;w0;e:;w0;g:;=1031;w0;');
        Check('P', '3sxg', 's:;i;w0;x:;!PO;w0;g:;=1031;w0;');
        Check('P', '3sug', 's:;i;w0;u:;=F!PO;w0;g:;=1031;w0;');
        Check('P', '3s0rg', 's:;i;w0;r:;w0;g:;i;=-1;w0;');
        Check('P', '2grg', 'g:;i;=-1;w1;r:;w1;g:;i;=-1;w2;');
        Check('P', '2srg', 's:;i;w1;r:;w1;g:;i;=-1;w2;');
        Check('P', '2seg', 's:;i;w1;e:;w1;g:;=1031;w1;');
        CheckRaises('P', '2sxg', '!PO');
    end;

    [Test]
    procedure Language_Quit_Rdlc()
    begin
        Check('R', '3grg', 'g:;i;=-1;w0;r:;w0;g:;i;=-1;w0;');
        Check('R', '3geg', 'g:;i;=-1;w0;e:;w0;g:;=-1;w0;');
        Check('R', '3gxg', 'g:;i;=-1;w0;x:;w0;g:;=-1;w0;');
        Check('R', '3gug', 'g:;i;=-1;w0;u:;=F;w0;g:;=-1;w0;');
        Check('R', '3srg', 's:;i;w0;r:;w0;g:;i;=-1;w0;');
        Check('R', '3seg', 's:;i;w0;e:;w0;g:;=1031;w0;');
        Check('R', '3sxg', 's:;i;w0;x:;w0;g:;=1031;w0;');
        Check('R', '3sug', 's:;i;w0;u:;=F;w0;g:;=1031;w0;');
        Check('R', '3s0rg', 's:;i;w0;r:;w0;g:;i;=-1;w0;');
        Check('R', '2grg', 'g:;i;=-1;w1;r:;w1;g:;i;=-1;w2;');
        Check('R', '2srg', 's:;i;w1;r:;w1;g:;i;=-1;w2;');
        Check('R', '2seg', 's:;i;w1;e:;w1;g:;=1031;w1;');
        Check('R', '2sxg', 's:;i;w1;x:;w1;g:;=1031;w1;');
    end;

    // OnInitReport raised at a Language use: the variable is still new, so the next use runs OnInitReport again.
    [Test]
    procedure Language_AfterRaise_ProcessingOnly()
    begin
        Check('P', '1grg', 'g:;i;!B;w0;r:;i;!B;w0;g:;i;!B;w0;');
        Check('P', '1srg', 's:;i;!B;w0;r:;i;!B;w0;g:;i;!B;w0;');
        Check('P', '1s0rg', 's:;i;!B;w0;r:;i;p;w0;g:;i;=-1;w0;');
        Check('P', '1s0eg', 's:;i;!B;w0;e:;i;p;w0;g:;=-1;w0;');
        Check('P', '1s0xg', 's:;i;!B;w0;x:;i;!PO;w0;g:;=-1;w0;');
    end;

    [Test]
    procedure Language_AfterRaise_Rdlc()
    begin
        Check('R', '1grg', 'g:;i;!B;w0;r:;i;!B;w0;g:;i;!B;w0;');
        Check('R', '1srg', 's:;i;!B;w0;r:;i;!B;w0;g:;i;!B;w0;');
        Check('R', '1s0rg', 's:;i;!B;w0;r:;i;p;w0;g:;i;=-1;w0;');
        Check('R', '1s0eg', 's:;i;!B;w0;e:;i;p;w0;g:;=-1;w0;');
        Check('R', '1s0xg', 's:;i;!B;w0;x:;i;p;w0;g:;=-1;w0;');
    end;
}
