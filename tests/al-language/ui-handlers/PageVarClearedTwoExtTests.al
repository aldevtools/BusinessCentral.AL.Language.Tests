// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Assert; "LT PVC Trace" and the pages "LT PVC Two CA"/"LI" of the support app
// Probe: written against al-runner issue 6924. What a Page variable holds after its RunModal ends in an error: page
// global, page extension global, LookupMode, Editable, Caption, GetRecord, OnInit. One fact per test.
// Close triggers of two page extensions, one in the page's app (X) and one in this app (Y), when the modal handler
// raises and the platform closes the page. Trace: q/c = page, qx/cx = X, qy/cy = Y.

pageextension 84984 "LT PVC Two CA Y" extends "LT PVC Two CA"
{
    var
        YG: Integer;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(LTPvcYTrace.Site('qy'));
    end;

    trigger OnClosePage()
    begin
        LTPvcYTrace.Site('cy');
    end;

    procedure LTPvcSetYG(N: Integer)
    begin
        YG := N;
    end;

    procedure LTPvcGetYG(): Integer
    begin
        exit(YG);
    end;

    var
        LTPvcYTrace: Codeunit "LT PVC Trace";
}

pageextension 84985 "LT PVC Two LI Y" extends "LT PVC Two LI"
{
    var
        YG: Integer;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(LTPvcYTrace.Site('qy'));
    end;

    trigger OnClosePage()
    begin
        LTPvcYTrace.Site('cy');
    end;

    procedure LTPvcSetYG(N: Integer)
    begin
        YG := N;
    end;

    procedure LTPvcGetYG(): Integer
    begin
        exit(YG);
    end;

    var
        LTPvcYTrace: Codeunit "LT PVC Trace";
}

codeunit 84963 "LT PVC Two Ext Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Trace: Codeunit "LT PVC Trace";
        Assert: Codeunit Assert;
        Got: Text;
        Ran: Integer;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_TwoExtensions_AllowAll()
    var
        P: Page "LT PVC Two CA";
    begin
        Trace.Reset('', '');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=Dialog:ERR_H | trace=q;qx;qy;c;cx;cy;', Got, 'CA_TwoExtensions_AllowAll');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_TwoExtensions_RefuseOwnQuery()
    var
        P: Page "LT PVC Two CA";
    begin
        Trace.Reset('q', '');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=FormCloseNotAllowed:The page cannot be closed at this time. | trace=q;qx;qy;', Got, 'CA_TwoExtensions_RefuseOwnQuery');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_TwoExtensions_RefuseExtOfPageAppQuery()
    var
        P: Page "LT PVC Two CA";
    begin
        Trace.Reset('qx', '');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=FormCloseNotAllowed:The page cannot be closed at this time. | trace=q;qx;qy;', Got, 'CA_TwoExtensions_RefuseExtOfPageAppQuery');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_TwoExtensions_RefuseExtOfOtherAppQuery()
    var
        P: Page "LT PVC Two CA";
    begin
        Trace.Reset('qy', '');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=FormCloseNotAllowed:The page cannot be closed at this time. | trace=q;qx;qy;', Got, 'CA_TwoExtensions_RefuseExtOfOtherAppQuery');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_TwoExtensions_ErrorOwnQuery()
    var
        P: Page "LT PVC Two CA";
    begin
        Trace.Reset('', 'q');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_q | trace=q;', Got, 'CA_TwoExtensions_ErrorOwnQuery');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_TwoExtensions_ErrorExtOfPageAppQuery()
    var
        P: Page "LT PVC Two CA";
    begin
        Trace.Reset('', 'qx');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_qx | trace=q;qx;', Got, 'CA_TwoExtensions_ErrorExtOfPageAppQuery');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_TwoExtensions_ErrorExtOfOtherAppQuery()
    var
        P: Page "LT PVC Two CA";
    begin
        Trace.Reset('', 'qy');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_qy | trace=q;qx;qy;', Got, 'CA_TwoExtensions_ErrorExtOfOtherAppQuery');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_TwoExtensions_ErrorOwnClose()
    var
        P: Page "LT PVC Two CA";
    begin
        Trace.Reset('', 'c');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_c | trace=q;qx;qy;c;', Got, 'CA_TwoExtensions_ErrorOwnClose');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_TwoExtensions_ErrorExtOfPageAppClose()
    var
        P: Page "LT PVC Two CA";
    begin
        Trace.Reset('', 'cx');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_cx | trace=q;qx;qy;c;cx;', Got, 'CA_TwoExtensions_ErrorExtOfPageAppClose');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_TwoExtensions_ErrorExtOfOtherAppClose()
    var
        P: Page "LT PVC Two CA";
    begin
        Trace.Reset('', 'cy');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_cy | trace=q;qx;qy;c;cx;cy;', Got, 'CA_TwoExtensions_ErrorExtOfOtherAppClose');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_TwoExtensions_AllowAll()
    var
        P: Page "LT PVC Two LI";
    begin
        Trace.Reset('', '');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=Dialog:ERR_H | trace=q;qx;qy;c;cx;cy;', Got, 'LI_TwoExtensions_AllowAll');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_TwoExtensions_RefuseOwnQuery()
    var
        P: Page "LT PVC Two LI";
    begin
        Trace.Reset('q', '');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=FormCloseNotAllowed:The page cannot be closed at this time. | trace=q;qx;qy;', Got, 'LI_TwoExtensions_RefuseOwnQuery');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_TwoExtensions_RefuseExtOfPageAppQuery()
    var
        P: Page "LT PVC Two LI";
    begin
        Trace.Reset('qx', '');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=FormCloseNotAllowed:The page cannot be closed at this time. | trace=q;qx;qy;', Got, 'LI_TwoExtensions_RefuseExtOfPageAppQuery');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_TwoExtensions_RefuseExtOfOtherAppQuery()
    var
        P: Page "LT PVC Two LI";
    begin
        Trace.Reset('qy', '');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=FormCloseNotAllowed:The page cannot be closed at this time. | trace=q;qx;qy;', Got, 'LI_TwoExtensions_RefuseExtOfOtherAppQuery');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_TwoExtensions_ErrorOwnQuery()
    var
        P: Page "LT PVC Two LI";
    begin
        Trace.Reset('', 'q');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_q | trace=q;', Got, 'LI_TwoExtensions_ErrorOwnQuery');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_TwoExtensions_ErrorExtOfPageAppQuery()
    var
        P: Page "LT PVC Two LI";
    begin
        Trace.Reset('', 'qx');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_qx | trace=q;qx;', Got, 'LI_TwoExtensions_ErrorExtOfPageAppQuery');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_TwoExtensions_ErrorExtOfOtherAppQuery()
    var
        P: Page "LT PVC Two LI";
    begin
        Trace.Reset('', 'qy');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_qy | trace=q;qx;qy;', Got, 'LI_TwoExtensions_ErrorExtOfOtherAppQuery');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_TwoExtensions_ErrorOwnClose()
    var
        P: Page "LT PVC Two LI";
    begin
        Trace.Reset('', 'c');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_c | trace=q;qx;qy;c;', Got, 'LI_TwoExtensions_ErrorOwnClose');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_TwoExtensions_ErrorExtOfPageAppClose()
    var
        P: Page "LT PVC Two LI";
    begin
        Trace.Reset('', 'cx');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_cx | trace=q;qx;qy;c;cx;', Got, 'LI_TwoExtensions_ErrorExtOfPageAppClose');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_TwoExtensions_ErrorExtOfOtherAppClose()
    var
        P: Page "LT PVC Two LI";
    begin
        Trace.Reset('', 'cy');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | trace=' + Trace.Get();
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_cy | trace=q;qx;qy;c;cx;cy;', Got, 'LI_TwoExtensions_ErrorExtOfOtherAppClose');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_TwoExtensions_Cleared_ExtOfPageAppGlobal()
    var
        P: Page "LT PVC Two CA";
    begin
        Trace.Reset('', '');
        P.LTPvcSetXG(5);
        asserterror P.RunModal();
        Got := Format(P.LTPvcGetXG());
        Assert.AreEqual('0', Got, 'CA_TwoExtensions_Cleared_ExtOfPageAppGlobal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_TwoExtensions_Cleared_ExtOfOtherAppGlobal()
    var
        P: Page "LT PVC Two CA";
    begin
        Trace.Reset('', '');
        P.LTPvcSetYG(5);
        asserterror P.RunModal();
        Got := Format(P.LTPvcGetYG());
        Assert.AreEqual('0', Got, 'CA_TwoExtensions_Cleared_ExtOfOtherAppGlobal');
    end;

    [ModalPageHandler]
    procedure HCA(var T: TestPage "LT PVC Two CA")
    begin
        Error('ERR_H');
    end;

    [ModalPageHandler]
    procedure HLI(var T: TestPage "LT PVC Two LI")
    begin
        Error('ERR_H');
    end;
}
