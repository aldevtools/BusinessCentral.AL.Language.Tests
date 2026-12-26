// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: Assert; pages of ModalCloseWalkPages.al; "LT MCW Log" (ModalCloseWalkLog.al)
// local object: see ModalCloseWalkPages.al.
// Probe: al-runner issue 6924. A ModalPageHandler (or a page action it invokes) raises an error and the platform closes the page. Measured
//   on BC 28.5 (standalone); the pull request run covers 27.5 and 29.0.
// Area: which close code runs, in which order, what an error, a Commit or a Message inside it does, over host page kinds and 0 to 3 parts.
//   One walk: the parts (last in the layout first), then the host. Query phase per page: OnQueryClosePage, extension, every
//   OnQueryClosePageEvent subscriber; all run whatever an earlier one answered; a refusal ends the walk after that page. Then the close phase
//   in the same order. The order of pages, the refusal and the CloseAction per run form are also held by ModalLookupParts.al,
//   ModalLookupPartsSrc.al and modal-close-events/; this file holds them only as part of the rows above.
// Each row is: err=<code>:<text>|t=<trace>|rows=<rows left>|g=<global of the Page variable afterwards, -1 without a variable>.

codeunit 70015 "LT MCW Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT MCW Log";
        Differences: Text;

    // Trigger, extension and first subscriber answer false: the second subscriber still runs and sees AllowClose as subscribers left it.
    [Test]
    [HandlerFunctions('Hdl_C0,Hdl_C1,Hdl_C2,Hdl_C3,Hdl_L0,Hdl_L1,Hdl_L2,Hdl_L3,Hdl_Q0,Hdl_Q1,Hdl_Q2,Hdl_Q3,Hdl_N0,Hdl_N1,Hdl_N2,Hdl_N3,Hdl_D0,Hdl_D1,Hdl_D2,Hdl_D3,Hdl_W0,Hdl_W1,Hdl_W2,Hdl_W3,Hdl_F1,Hdl_F2,Hdl_F3')]
    procedure Walk_AllSitesOfAPageRun_WhateverEarlierOnesAnswered()
    begin
        Differences := '';
        Check('C0', Run_C0_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('C1', Run_C1_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('C2', Run_C2_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('C3', Run_C3_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('L0', Run_L0_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('L1', Run_L1_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('L2', Run_L2_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('L3', Run_L3_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('Q0', Run_Q0_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('Q1', Run_Q1_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('Q2', Run_Q2_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('Q3', Run_Q3_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('N0', Run_N0_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('N1', Run_N1_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('N2', Run_N2_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('N3', Run_N3_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('D0', Run_D0_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('D1', Run_D1_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('D2', Run_D2_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('D3', Run_D3_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('W0', Run_W0_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('W1', Run_W1_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('W2', Run_W2_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('W3', Run_W3_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('F1', Run_F1_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('F2', Run_F2_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Check('F3', Run_F3_V('H.q=F;H.qx=F;H.qe=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(0)|rows=|g=0');
        Assert.AreEqual('', Differences, 'Rows that differ from BC');
    end;

    // Only the extension answers false: both subscribers run with AllowClose still true; the walk ends after that page.
    [Test]
    [HandlerFunctions('Hdl_C0,Hdl_C1,Hdl_C2,Hdl_C3,Hdl_L0,Hdl_L1,Hdl_L2,Hdl_L3,Hdl_Q0,Hdl_Q1,Hdl_Q2,Hdl_Q3,Hdl_N0,Hdl_N1,Hdl_N2,Hdl_N3,Hdl_D0,Hdl_D1,Hdl_D2,Hdl_D3,Hdl_W0,Hdl_W1,Hdl_W2,Hdl_W3,Hdl_F1,Hdl_F2,Hdl_F3')]
    procedure Walk_ExtensionRefuses_BothSubscribersStillRun()
    begin
        Differences := '';
        Check('C0', Run_C0_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('C1', Run_C1_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('C2', Run_C2_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('C3', Run_C3_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('L0', Run_L0_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('L1', Run_L1_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('L2', Run_L2_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('L3', Run_L3_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('Q0', Run_Q0_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('Q1', Run_Q1_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('Q2', Run_Q2_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('Q3', Run_Q3_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('N0', Run_N0_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('N1', Run_N1_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('N2', Run_N2_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('N3', Run_N3_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('D0', Run_D0_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('D1', Run_D1_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('D2', Run_D2_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('D3', Run_D3_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('W0', Run_W0_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('W1', Run_W1_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('W2', Run_W2_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('W3', Run_W3_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('F1', Run_F1_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('F2', Run_F2_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Check('F3', Run_F3_V('H.qx=F', false),
          'err=FormCloseNotAllowed:The page cannot be closed at this time.|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=0');
        Assert.AreEqual('', Differences, 'Rows that differ from BC');
    end;

    // An error in query-close code is a Message: without a MessageHandler RunModal raises MissingUIHandler. No OnClosePage runs.
    [Test]
    [HandlerFunctions('Hdl_C0,Hdl_C1,Hdl_C2,Hdl_C3,Hdl_L0,Hdl_L1,Hdl_L2,Hdl_L3,Hdl_Q0,Hdl_Q1,Hdl_Q2,Hdl_Q3,Hdl_N0,Hdl_N1,Hdl_N2,Hdl_N3,Hdl_D0,Hdl_D1,Hdl_D2,Hdl_D3,Hdl_W0,Hdl_W1,Hdl_W2,Hdl_W3,Hdl_F1,Hdl_F2,Hdl_F3')]
    procedure QueryError_NoMessageHandler_WalkEndsWithMissingUIHandler()
    begin
        Differences := '';
        Check('C0', Run_C0_V('H.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.qe|t=hd H.q(OK) H.qx(OK) H.qe(1)|rows=|g=0');
        Check('C1', Run_C1_V('A.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:A.qe|t=hd A.q(None) A.qx(None) A.qe(1)|rows=|g=0');
        Check('C2', Run_C2_V('B.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:B.qe|t=hd B.q(None) B.qx(None) B.qe(1)|rows=|g=0');
        Check('C3', Run_C3_V('C.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:C.qe|t=hd C.q(None) C.qx(None) C.qe(1)|rows=|g=0');
        Check('L0', Run_L0_V('H.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.qe|t=hd H.q(OK) H.qx(OK) H.qe(1)|rows=|g=0');
        Check('L1', Run_L1_V('A.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:A.qe|t=hd A.q(None) A.qx(None) A.qe(1)|rows=|g=0');
        Check('L2', Run_L2_V('B.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:B.qe|t=hd B.q(None) B.qx(None) B.qe(1)|rows=|g=0');
        Check('L3', Run_L3_V('C.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:C.qe|t=hd C.q(None) C.qx(None) C.qe(1)|rows=|g=0');
        Check('Q0', Run_Q0_V('H.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.qe|t=hd H.q(OK) H.qx(OK) H.qe(1)|rows=|g=0');
        Check('Q1', Run_Q1_V('A.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:A.qe|t=hd A.q(None) A.qx(None) A.qe(1)|rows=|g=0');
        Check('Q2', Run_Q2_V('B.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:B.qe|t=hd B.q(None) B.qx(None) B.qe(1)|rows=|g=0');
        Check('Q3', Run_Q3_V('C.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:C.qe|t=hd C.q(None) C.qx(None) C.qe(1)|rows=|g=0');
        Check('N0', Run_N0_V('H.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.qe|t=hd H.q(OK) H.qx(OK) H.qe(1)|rows=|g=0');
        Check('N1', Run_N1_V('A.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:A.qe|t=hd A.q(None) A.qx(None) A.qe(1)|rows=|g=0');
        Check('N2', Run_N2_V('B.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:B.qe|t=hd B.q(None) B.qx(None) B.qe(1)|rows=|g=0');
        Check('N3', Run_N3_V('C.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:C.qe|t=hd C.q(None) C.qx(None) C.qe(1)|rows=|g=0');
        Check('D0', Run_D0_V('H.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.qe|t=hd H.q(OK) H.qx(OK) H.qe(1)|rows=|g=0');
        Check('D1', Run_D1_V('A.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:A.qe|t=hd A.q(None) A.qx(None) A.qe(1)|rows=|g=0');
        Check('D2', Run_D2_V('B.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:B.qe|t=hd B.q(None) B.qx(None) B.qe(1)|rows=|g=0');
        Check('D3', Run_D3_V('C.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:C.qe|t=hd C.q(None) C.qx(None) C.qe(1)|rows=|g=0');
        Check('W0', Run_W0_V('H.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.qe|t=hd H.q(OK) H.qx(OK) H.qe(1)|rows=|g=0');
        Check('W1', Run_W1_V('A.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:A.qe|t=hd A.q(None) A.qx(None) A.qe(1)|rows=|g=0');
        Check('W2', Run_W2_V('B.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:B.qe|t=hd B.q(None) B.qx(None) B.qe(1)|rows=|g=0');
        Check('W3', Run_W3_V('C.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:C.qe|t=hd C.q(None) C.qx(None) C.qe(1)|rows=|g=0');
        Check('F1', Run_F1_V('A.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:A.qe|t=hd A.q(None) A.qx(None) A.qe(1)|rows=|g=0');
        Check('F2', Run_F2_V('B.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:B.qe|t=hd B.q(None) B.qx(None) B.qe(1)|rows=|g=0');
        Check('F3', Run_F3_V('C.qe=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:C.qe|t=hd C.q(None) C.qx(None) C.qe(1)|rows=|g=0');
        Assert.AreEqual('', Differences, 'Rows that differ from BC');
    end;

    // With a MessageHandler the handler gets the text of the query-close error, then RunModal raises it (code Dialog). Nothing else runs.
    [Test]
    [HandlerFunctions('Hdl_C0,Hdl_C1,Hdl_C2,Hdl_C3,Hdl_L0,Hdl_L1,Hdl_L2,Hdl_L3,Hdl_Q0,Hdl_Q1,Hdl_Q2,Hdl_Q3,Hdl_N0,Hdl_N1,Hdl_N2,Hdl_N3,Hdl_D0,Hdl_D1,Hdl_D2,Hdl_D3,Hdl_W0,Hdl_W1,Hdl_W2,Hdl_W3,Hdl_F1,Hdl_F2,Hdl_F3,MsgHandler')]
    procedure QueryError_WithMessageHandler_HandlerGetsTheTextAndRunModalRaisesIt()
    begin
        Differences := '';
        Check('C0', Run_C0_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('C1', Run_C1_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('C2', Run_C2_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('C3', Run_C3_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('L0', Run_L0_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('L1', Run_L1_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('L2', Run_L2_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('L3', Run_L3_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('Q0', Run_Q0_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('Q1', Run_Q1_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('Q2', Run_Q2_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('Q3', Run_Q3_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('N0', Run_N0_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('N1', Run_N1_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('N2', Run_N2_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('N3', Run_N3_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('D0', Run_D0_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('D1', Run_D1_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('D2', Run_D2_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('D3', Run_D3_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('W0', Run_W0_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('W1', Run_W1_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('W2', Run_W2_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('W3', Run_W3_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('F1', Run_F1_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('F2', Run_F2_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Check('F3', Run_F3_V('H.qx=E', false),
          'err=Dialog:E:H.qx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) m[E:H.qx]|rows=|g=0');
        Assert.AreEqual('', Differences, 'Rows that differ from BC');
    end;

    // An error in OnClosePage skips that pages extension and subscribers only; the next pages close; RunModal raises the platform text.
    [Test]
    [HandlerFunctions('Hdl_C0,Hdl_C1,Hdl_C2,Hdl_C3,Hdl_L0,Hdl_L1,Hdl_L2,Hdl_L3,Hdl_Q0,Hdl_Q1,Hdl_Q2,Hdl_Q3,Hdl_N0,Hdl_N1,Hdl_N2,Hdl_N3,Hdl_D0,Hdl_D1,Hdl_D2,Hdl_D3,Hdl_W0,Hdl_W1,Hdl_W2,Hdl_W3,Hdl_F1,Hdl_F2,Hdl_F3')]
    procedure CloseError_EndsOnlyTheRestOfThatPage()
    begin
        Differences := '';
        Check('C0', Run_C0_V('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0');
        Check('C1', Run_C1_V('A.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:A.c|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c H.c H.cx H.ce H.cf|rows=|g=0');
        Check('C2', Run_C2_V('B.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('C3', Run_C3_V('C.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:C.c|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('L0', Run_L0_V('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0');
        Check('L1', Run_L1_V('A.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:A.c|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c H.c H.cx H.ce H.cf|rows=|g=0');
        Check('L2', Run_L2_V('B.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('L3', Run_L3_V('C.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:C.c|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('Q0', Run_Q0_V('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0');
        Check('Q1', Run_Q1_V('A.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:A.c|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c H.c H.cx H.ce H.cf|rows=|g=0');
        Check('Q2', Run_Q2_V('B.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('Q3', Run_Q3_V('C.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:C.c|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('N0', Run_N0_V('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0');
        Check('N1', Run_N1_V('A.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:A.c|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c H.c H.cx H.ce H.cf|rows=|g=0');
        Check('N2', Run_N2_V('B.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('N3', Run_N3_V('C.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:C.c|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('D0', Run_D0_V('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0');
        Check('D1', Run_D1_V('A.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:A.c|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c H.c H.cx H.ce H.cf|rows=|g=0');
        Check('D2', Run_D2_V('B.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('D3', Run_D3_V('C.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:C.c|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('W0', Run_W0_V('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0');
        Check('W1', Run_W1_V('A.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:A.c|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c H.c H.cx H.ce H.cf|rows=|g=0');
        Check('W2', Run_W2_V('B.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('W3', Run_W3_V('C.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:C.c|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('F1', Run_F1_V('A.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:A.c|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c H.c H.cx H.ce H.cf|rows=|g=0');
        Check('F2', Run_F2_V('B.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:B.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('F3', Run_F3_V('C.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:C.c|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Assert.AreEqual('', Differences, 'Rows that differ from BC');
    end;

    // Errors in the close code of two pages (one page only: one error): the error text holds the first one.
    [Test]
    [HandlerFunctions('Hdl_C0,Hdl_C1,Hdl_C2,Hdl_C3,Hdl_L0,Hdl_L1,Hdl_L2,Hdl_L3,Hdl_Q0,Hdl_Q1,Hdl_Q2,Hdl_Q3,Hdl_N0,Hdl_N1,Hdl_N2,Hdl_N3,Hdl_D0,Hdl_D1,Hdl_D2,Hdl_D3,Hdl_W0,Hdl_W1,Hdl_W2,Hdl_W3,Hdl_F1,Hdl_F2,Hdl_F3')]
    procedure CloseError_Twice_OnlyTheFirstTextIsReported()
    begin
        Differences := '';
        Check('C0', Run_C0_V('H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx|rows=|g=0');
        Check('C1', Run_C1_V('A.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:A.cx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx H.c H.cx|rows=|g=0');
        Check('C2', Run_C2_V('B.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:B.cx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('C3', Run_C3_V('C.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:C.cx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('L0', Run_L0_V('H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx|rows=|g=0');
        Check('L1', Run_L1_V('A.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:A.cx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx H.c H.cx|rows=|g=0');
        Check('L2', Run_L2_V('B.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:B.cx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('L3', Run_L3_V('C.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:C.cx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('Q0', Run_Q0_V('H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx|rows=|g=0');
        Check('Q1', Run_Q1_V('A.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:A.cx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx H.c H.cx|rows=|g=0');
        Check('Q2', Run_Q2_V('B.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:B.cx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('Q3', Run_Q3_V('C.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:C.cx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('N0', Run_N0_V('H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx|rows=|g=0');
        Check('N1', Run_N1_V('A.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:A.cx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx H.c H.cx|rows=|g=0');
        Check('N2', Run_N2_V('B.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:B.cx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('N3', Run_N3_V('C.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:C.cx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('D0', Run_D0_V('H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx|rows=|g=0');
        Check('D1', Run_D1_V('A.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:A.cx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx H.c H.cx|rows=|g=0');
        Check('D2', Run_D2_V('B.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:B.cx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('D3', Run_D3_V('C.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:C.cx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('W0', Run_W0_V('H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx|rows=|g=0');
        Check('W1', Run_W1_V('A.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:A.cx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx H.c H.cx|rows=|g=0');
        Check('W2', Run_W2_V('B.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:B.cx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('W3', Run_W3_V('C.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:C.cx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('F1', Run_F1_V('A.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:A.cx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx H.c H.cx|rows=|g=0');
        Check('F2', Run_F2_V('B.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:B.cx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('F3', Run_F3_V('C.cx=E;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:C.cx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Assert.AreEqual('', Differences, 'Rows that differ from BC');
    end;

    // Write and Commit in a subscriber of OnClosePage, then an error: the rows written before the Commit stay, also the tests own.
    [Test]
    [HandlerFunctions('Hdl_C0,Hdl_C1,Hdl_C2,Hdl_C3,Hdl_L0,Hdl_L1,Hdl_L2,Hdl_L3,Hdl_Q0,Hdl_Q1,Hdl_Q2,Hdl_Q3,Hdl_N0,Hdl_N1,Hdl_N2,Hdl_N3,Hdl_D0,Hdl_D1,Hdl_D2,Hdl_D3,Hdl_W0,Hdl_W1,Hdl_W2,Hdl_W3,Hdl_F1,Hdl_F2,Hdl_F3')]
    procedure CloseCode_CommitKeepsTheRows()
    begin
        Differences := '';
        Check('C0', Run_C0_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('C1', Run_C1_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('C2', Run_C2_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('C3', Run_C3_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('L0', Run_L0_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('L1', Run_L1_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('L2', Run_L2_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('L3', Run_L3_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('Q0', Run_Q0_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('Q1', Run_Q1_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('Q2', Run_Q2_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('Q3', Run_Q3_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('N0', Run_N0_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('N1', Run_N1_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('N2', Run_N2_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('N3', Run_N3_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('D0', Run_D0_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('D1', Run_D1_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('D2', Run_D2_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('D3', Run_D3_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('W0', Run_W0_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('W1', Run_W1_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('W2', Run_W2_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('W3', Run_W3_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('F1', Run_F1_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('F2', Run_F2_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Check('F3', Run_F3_V('H.ce=WKE', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.ce|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce|rows=H.CE,PRE,|g=0');
        Assert.AreEqual('', Differences, 'Rows that differ from BC');
    end;

    // A write in OnClosePage without a Commit, then an error in a later page: all uncommitted rows are gone.
    [Test]
    [HandlerFunctions('Hdl_C0,Hdl_C1,Hdl_C2,Hdl_C3,Hdl_L0,Hdl_L1,Hdl_L2,Hdl_L3,Hdl_Q0,Hdl_Q1,Hdl_Q2,Hdl_Q3,Hdl_N0,Hdl_N1,Hdl_N2,Hdl_N3,Hdl_D0,Hdl_D1,Hdl_D2,Hdl_D3,Hdl_W0,Hdl_W1,Hdl_W2,Hdl_W3,Hdl_F1,Hdl_F2,Hdl_F3')]
    procedure CloseCode_WriteWithoutCommit_IsRolledBack()
    begin
        Differences := '';
        Check('C0', Run_C0_V('H.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx|rows=|g=0');
        Check('C1', Run_C1_V('A.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('C2', Run_C2_V('B.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('C3', Run_C3_V('C.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('L0', Run_L0_V('H.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx|rows=|g=0');
        Check('L1', Run_L1_V('A.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('L2', Run_L2_V('B.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('L3', Run_L3_V('C.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('Q0', Run_Q0_V('H.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx|rows=|g=0');
        Check('Q1', Run_Q1_V('A.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('Q2', Run_Q2_V('B.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('Q3', Run_Q3_V('C.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('N0', Run_N0_V('H.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx|rows=|g=0');
        Check('N1', Run_N1_V('A.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('N2', Run_N2_V('B.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('N3', Run_N3_V('C.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('D0', Run_D0_V('H.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx|rows=|g=0');
        Check('D1', Run_D1_V('A.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('D2', Run_D2_V('B.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('D3', Run_D3_V('C.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('W0', Run_W0_V('H.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c H.cx|rows=|g=0');
        Check('W1', Run_W1_V('A.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('W2', Run_W2_V('B.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('W3', Run_W3_V('C.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('F1', Run_F1_V('A.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('F2', Run_F2_V('B.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Check('F3', Run_F3_V('C.c=W;H.cx=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.cx|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) C.c C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx|rows=|g=0');
        Assert.AreEqual('', Differences, 'Rows that differ from BC');
    end;

    // A Message in query-close and close code calls the MessageHandler at that place; the walk and the error are unchanged.
    [Test]
    [HandlerFunctions('Hdl_C0,Hdl_C1,Hdl_C2,Hdl_C3,Hdl_L0,Hdl_L1,Hdl_L2,Hdl_L3,Hdl_Q0,Hdl_Q1,Hdl_Q2,Hdl_Q3,Hdl_N0,Hdl_N1,Hdl_N2,Hdl_N3,Hdl_D0,Hdl_D1,Hdl_D2,Hdl_D3,Hdl_W0,Hdl_W1,Hdl_W2,Hdl_W3,Hdl_F1,Hdl_F2,Hdl_F3,MsgHandler')]
    procedure Message_InCloseCode_ReachesTheHandlerInPlace()
    begin
        Differences := '';
        Check('C0', Run_C0_V('H.q=M;H.cx=M', false),
          'err=Dialog:HERR|t=hd H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) H.c H.cx m[M:H.cx] H.ce H.cf|rows=|g=0');
        Check('C1', Run_C1_V('H.q=M;A.c=M', false),
          'err=Dialog:HERR|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) A.c m[M:A.c] A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('C2', Run_C2_V('H.q=M;B.c=M', false),
          'err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) B.c m[M:B.c] B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('C3', Run_C3_V('H.q=M;C.c=M', false),
          'err=Dialog:HERR|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) C.c m[M:C.c] C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('L0', Run_L0_V('H.q=M;H.cx=M', false),
          'err=Dialog:HERR|t=hd H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) H.c H.cx m[M:H.cx] H.ce H.cf|rows=|g=0');
        Check('L1', Run_L1_V('H.q=M;A.c=M', false),
          'err=Dialog:HERR|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) A.c m[M:A.c] A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('L2', Run_L2_V('H.q=M;B.c=M', false),
          'err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) B.c m[M:B.c] B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('L3', Run_L3_V('H.q=M;C.c=M', false),
          'err=Dialog:HERR|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) C.c m[M:C.c] C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('Q0', Run_Q0_V('H.q=M;H.cx=M', false),
          'err=Dialog:HERR|t=hd H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) H.c H.cx m[M:H.cx] H.ce H.cf|rows=|g=0');
        Check('Q1', Run_Q1_V('H.q=M;A.c=M', false),
          'err=Dialog:HERR|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) A.c m[M:A.c] A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('Q2', Run_Q2_V('H.q=M;B.c=M', false),
          'err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) B.c m[M:B.c] B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('Q3', Run_Q3_V('H.q=M;C.c=M', false),
          'err=Dialog:HERR|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) C.c m[M:C.c] C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('N0', Run_N0_V('H.q=M;H.cx=M', false),
          'err=Dialog:HERR|t=hd H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) H.c H.cx m[M:H.cx] H.ce H.cf|rows=|g=0');
        Check('N1', Run_N1_V('H.q=M;A.c=M', false),
          'err=Dialog:HERR|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) A.c m[M:A.c] A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('N2', Run_N2_V('H.q=M;B.c=M', false),
          'err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) B.c m[M:B.c] B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('N3', Run_N3_V('H.q=M;C.c=M', false),
          'err=Dialog:HERR|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) C.c m[M:C.c] C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('D0', Run_D0_V('H.q=M;H.cx=M', false),
          'err=Dialog:HERR|t=hd H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) H.c H.cx m[M:H.cx] H.ce H.cf|rows=|g=0');
        Check('D1', Run_D1_V('H.q=M;A.c=M', false),
          'err=Dialog:HERR|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) A.c m[M:A.c] A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('D2', Run_D2_V('H.q=M;B.c=M', false),
          'err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) B.c m[M:B.c] B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('D3', Run_D3_V('H.q=M;C.c=M', false),
          'err=Dialog:HERR|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) C.c m[M:C.c] C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('W0', Run_W0_V('H.q=M;H.cx=M', false),
          'err=Dialog:HERR|t=hd H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) H.c H.cx m[M:H.cx] H.ce H.cf|rows=|g=0');
        Check('W1', Run_W1_V('H.q=M;A.c=M', false),
          'err=Dialog:HERR|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) A.c m[M:A.c] A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('W2', Run_W2_V('H.q=M;B.c=M', false),
          'err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) B.c m[M:B.c] B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('W3', Run_W3_V('H.q=M;C.c=M', false),
          'err=Dialog:HERR|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) C.c m[M:C.c] C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('F1', Run_F1_V('H.q=M;A.c=M', false),
          'err=Dialog:HERR|t=hd A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) A.c m[M:A.c] A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('F2', Run_F2_V('H.q=M;B.c=M', false),
          'err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) B.c m[M:B.c] B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Check('F3', Run_F3_V('H.q=M;C.c=M', false),
          'err=Dialog:HERR|t=hd C.q(None) C.qx(None) C.qe(1) C.qf(1) B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) m[M:H.q] H.qx(OK) H.qe(1) H.qf(1) C.c m[M:C.c] C.cx C.ce C.cf B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c H.cx H.ce H.cf|rows=|g=0');
        Assert.AreEqual('', Differences, 'Rows that differ from BC');
    end;

    // Page variable or Page.RunModal, result used or not, LookupMode, handler or action error: only the hosts CloseAction differs.
    [Test]
    [HandlerFunctions('Hdl_C2,Hdl_L0')]
    procedure RunForm_DecidesOnlyTheHostCloseAction_WithErrorsInCloseCode()
    begin
        Differences := '';
        Check('C2 V H.q=E', Run_C2_V('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0');
        Check('C2 V H.c=E', Run_C2_V('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0');
        Check('C2 VA H.q=E', Run_C2_VA('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0');
        Check('C2 VA H.c=E', Run_C2_VA('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0');
        Check('C2 VT H.q=E', Run_C2_VT('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=0');
        Check('C2 VT H.c=E', Run_C2_VT('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0');
        Check('C2 VF H.q=E', Run_C2_VF('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0');
        Check('C2 VF H.c=E', Run_C2_VF('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0');
        Check('C2 S H.q=E', Run_C2_S('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=-1');
        Check('C2 S H.c=E', Run_C2_S('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1');
        Check('C2 SA H.q=E', Run_C2_SA('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=-1');
        Check('C2 SA H.c=E', Run_C2_SA('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1');
        Check('C2 SR H.q=E', Run_C2_SR('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=-1');
        Check('C2 SR H.c=E', Run_C2_SR('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1');
        Check('C2 SRA H.q=E', Run_C2_SRA('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel)|rows=|g=-1');
        Check('C2 SRA H.c=E', Run_C2_SRA('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1');
        Check('C2 V action error H.q=E', Run_C2_V('H.q=E', true),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=0');
        Check('C2 V action error H.c=E', Run_C2_V('H.c=E', true),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=0');
        Check('L0 V H.q=E', Run_L0_V('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0');
        Check('L0 V H.c=E', Run_L0_V('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0');
        Check('L0 VA H.q=E', Run_L0_VA('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0');
        Check('L0 VA H.c=E', Run_L0_VA('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0');
        Check('L0 VT H.q=E', Run_L0_VT('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=0');
        Check('L0 VT H.c=E', Run_L0_VT('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=0');
        Check('L0 VF H.q=E', Run_L0_VF('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0');
        Check('L0 VF H.c=E', Run_L0_VF('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0');
        Check('L0 S H.q=E', Run_L0_S('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=-1');
        Check('L0 S H.c=E', Run_L0_S('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=-1');
        Check('L0 SA H.q=E', Run_L0_SA('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=-1');
        Check('L0 SA H.c=E', Run_L0_SA('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=-1');
        Check('L0 SR H.q=E', Run_L0_SR('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=-1');
        Check('L0 SR H.c=E', Run_L0_SR('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=-1');
        Check('L0 SRA H.q=E', Run_L0_SRA('H.q=E', false),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(LookupCancel)|rows=|g=-1');
        Check('L0 SRA H.c=E', Run_L0_SRA('H.c=E', false),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(LookupCancel) H.qx(LookupCancel) H.qe(1) H.qf(1) H.c|rows=|g=-1');
        Check('L0 V action error H.q=E', Run_L0_V('H.q=E', true),
          'err=MissingUIHandler:Unhandled UI: Message E:H.q|t=hd H.q(OK)|rows=|g=0');
        Check('L0 V action error H.c=E', Run_L0_V('H.c=E', true),
          'err=TestWrapped:One or more errors occurred while closing the page.\\E:H.c|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=0');
        Assert.AreEqual('', Differences, 'Rows that differ from BC');
    end;

    // RunModal in a procedure below asserterror: the same walk runs, and the handler error stays whatever the close code did.
    [Test]
    [HandlerFunctions('Hdl_C2,Hdl_L0')]
    procedure RunModalOneFrameBelow_KeepsTheHandlerError()
    begin
        Differences := '';
        Check('C2 H.q=E', Run_C2_V_Below('H.q=E', false),
          'err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK)|rows=|g=-1');
        Check('C2 H.c=E', Run_C2_V_Below('H.c=E', false),
          'err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1) A.q(None) A.qx(None) A.qe(1) A.qf(1) H.q(OK) H.qx(OK) H.qe(1) H.qf(1) B.c B.cx B.ce B.cf A.c A.cx A.ce A.cf H.c|rows=|g=-1');
        Check('C2 B.q=F', Run_C2_V_Below('B.q=F', false),
          'err=Dialog:HERR|t=hd B.q(None) B.qx(None) B.qe(1) B.qf(1)|rows=|g=-1');
        Check('L0 H.q=E', Run_L0_V_Below('H.q=E', false),
          'err=Dialog:HERR|t=hd H.q(OK)|rows=|g=-1');
        Check('L0 H.c=E', Run_L0_V_Below('H.c=E', false),
          'err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1) H.c|rows=|g=-1');
        Check('L0 H.q=F', Run_L0_V_Below('H.q=F', false),
          'err=Dialog:HERR|t=hd H.q(OK) H.qx(OK) H.qe(1) H.qf(1)|rows=|g=-1');
        Assert.AreEqual('', Differences, 'Rows that differ from BC');
    end;

    local procedure Check(Row: Text; Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Differences += Row + ': ' + Actual + ' // ';
    end;

    local procedure Run_C0_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW C0";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_C1_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW C1";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_C2_S(Plan: Text; FailByAction: Boolean): Text
    begin
        Log.Start(Plan, FailByAction);
        asserterror Page.RunModal(Page::"LT MCW C2");
        Log.Caught();
        exit(Log.Result(-1));
    end;

    local procedure Run_C2_SA(Plan: Text; FailByAction: Boolean): Text
    var
        Act: Action;
    begin
        Log.Start(Plan, FailByAction);
        asserterror Act := Page.RunModal(Page::"LT MCW C2");
        Log.Caught();
        exit(Log.Result(-1));
    end;

    local procedure Run_C2_SR(Plan: Text; FailByAction: Boolean): Text
    var
        Src: Record "LT MC Close Row";
    begin
        Log.Start(Plan, FailByAction);
        if Src.FindFirst() then;
        asserterror Page.RunModal(Page::"LT MCW C2", Src);
        Log.Caught();
        exit(Log.Result(-1));
    end;

    local procedure Run_C2_SRA(Plan: Text; FailByAction: Boolean): Text
    var
        Src: Record "LT MC Close Row";
        Act: Action;
    begin
        Log.Start(Plan, FailByAction);
        if Src.FindFirst() then;
        asserterror Act := Page.RunModal(Page::"LT MCW C2", Src);
        Log.Caught();
        exit(Log.Result(-1));
    end;

    local procedure Run_C2_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW C2";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Open_C2()
    var
        P: Page "LT MCW C2";
    begin
        P.RunModal();
    end;

    local procedure Run_C2_V_Below(Plan: Text; FailByAction: Boolean): Text
    begin
        Log.Start(Plan, FailByAction);
        asserterror Open_C2();
        Log.Caught();
        exit(Log.Result(-1));
    end;

    local procedure Run_C2_VA(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW C2";
        Act: Action;
    begin
        Log.Start(Plan, FailByAction);
        asserterror Act := P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_C2_VF(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW C2";
    begin
        Log.Start(Plan, FailByAction);
        P.LookupMode(false);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_C2_VT(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW C2";
    begin
        Log.Start(Plan, FailByAction);
        P.LookupMode(true);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_C3_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW C3";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_L0_S(Plan: Text; FailByAction: Boolean): Text
    begin
        Log.Start(Plan, FailByAction);
        asserterror Page.RunModal(Page::"LT MCW L0");
        Log.Caught();
        exit(Log.Result(-1));
    end;

    local procedure Run_L0_SA(Plan: Text; FailByAction: Boolean): Text
    var
        Act: Action;
    begin
        Log.Start(Plan, FailByAction);
        asserterror Act := Page.RunModal(Page::"LT MCW L0");
        Log.Caught();
        exit(Log.Result(-1));
    end;

    local procedure Run_L0_SR(Plan: Text; FailByAction: Boolean): Text
    var
        Src: Record "LT MC Close Row";
    begin
        Log.Start(Plan, FailByAction);
        if Src.FindFirst() then;
        asserterror Page.RunModal(Page::"LT MCW L0", Src);
        Log.Caught();
        exit(Log.Result(-1));
    end;

    local procedure Run_L0_SRA(Plan: Text; FailByAction: Boolean): Text
    var
        Src: Record "LT MC Close Row";
        Act: Action;
    begin
        Log.Start(Plan, FailByAction);
        if Src.FindFirst() then;
        asserterror Act := Page.RunModal(Page::"LT MCW L0", Src);
        Log.Caught();
        exit(Log.Result(-1));
    end;

    local procedure Run_L0_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW L0";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Open_L0()
    var
        P: Page "LT MCW L0";
    begin
        P.RunModal();
    end;

    local procedure Run_L0_V_Below(Plan: Text; FailByAction: Boolean): Text
    begin
        Log.Start(Plan, FailByAction);
        asserterror Open_L0();
        Log.Caught();
        exit(Log.Result(-1));
    end;

    local procedure Run_L0_VA(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW L0";
        Act: Action;
    begin
        Log.Start(Plan, FailByAction);
        asserterror Act := P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_L0_VF(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW L0";
    begin
        Log.Start(Plan, FailByAction);
        P.LookupMode(false);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_L0_VT(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW L0";
    begin
        Log.Start(Plan, FailByAction);
        P.LookupMode(true);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_L1_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW L1";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_L2_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW L2";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_L3_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW L3";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_Q0_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW Q0";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_Q1_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW Q1";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_Q2_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW Q2";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_Q3_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW Q3";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_N0_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW N0";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_N1_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW N1";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_N2_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW N2";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_N3_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW N3";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_D0_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW D0";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_D1_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW D1";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_D2_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW D2";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_D3_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW D3";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_W0_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW W0";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_W1_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW W1";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_W2_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW W2";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_W3_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW W3";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_F1_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW F1";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_F2_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW F2";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;

    local procedure Run_F3_V(Plan: Text; FailByAction: Boolean): Text
    var
        P: Page "LT MCW F3";
    begin
        Log.Start(Plan, FailByAction);
        asserterror P.RunModal();
        Log.Caught();
        exit(Log.Result(P.GetG()));
    end;


    [ModalPageHandler]
    procedure Hdl_C0(var TP: TestPage "LT MCW C0")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_C1(var TP: TestPage "LT MCW C1")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_C2(var TP: TestPage "LT MCW C2")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_C3(var TP: TestPage "LT MCW C3")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_L0(var TP: TestPage "LT MCW L0")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_L1(var TP: TestPage "LT MCW L1")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_L2(var TP: TestPage "LT MCW L2")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_L3(var TP: TestPage "LT MCW L3")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_Q0(var TP: TestPage "LT MCW Q0")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_Q1(var TP: TestPage "LT MCW Q1")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_Q2(var TP: TestPage "LT MCW Q2")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_Q3(var TP: TestPage "LT MCW Q3")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_N0(var TP: TestPage "LT MCW N0")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_N1(var TP: TestPage "LT MCW N1")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_N2(var TP: TestPage "LT MCW N2")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_N3(var TP: TestPage "LT MCW N3")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_D0(var TP: TestPage "LT MCW D0")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_D1(var TP: TestPage "LT MCW D1")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_D2(var TP: TestPage "LT MCW D2")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_D3(var TP: TestPage "LT MCW D3")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_W0(var TP: TestPage "LT MCW W0")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_W1(var TP: TestPage "LT MCW W1")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_W2(var TP: TestPage "LT MCW W2")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_W3(var TP: TestPage "LT MCW W3")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_F1(var TP: TestPage "LT MCW F1")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_F2(var TP: TestPage "LT MCW F2")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [ModalPageHandler]
    procedure Hdl_F3(var TP: TestPage "LT MCW F3")
    begin
        Log.Note('hd');
        if Log.FailsByAction() then
            TP.Fail.Invoke()
        else
            Error('HERR');
    end;

    [MessageHandler]
    procedure MsgHandler(Msg: Text[1024])
    begin
        Log.Note('m[' + Msg + ']');
    end;
}
