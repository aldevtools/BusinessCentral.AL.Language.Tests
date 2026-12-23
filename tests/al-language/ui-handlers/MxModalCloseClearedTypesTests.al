// Issue 6924 (al-runtime-rs): what a Page variable holds after its RunModal ended in an error, on the page types that
// modal-close cases did not cover yet.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: table 55500 "MX Cl Row", control add-in "MX Cl AddIn", pages 55500..55520 (MxModalCloseClearedTypesPages.al)
// BC versions: 27.5+
codeunit 55501 "MX Cl Types Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    [HandlerFunctions('FailCardPart')]
    procedure CardPart_HandlerError_ClearsVariable()
    // CLAIM: when RunModal on a CardPart page ends in an error (the ModalPageHandler raises an error), the page variable is cleared.
    var
        P: Page "MX Cl CardPart";
    begin
        P.SetG(5);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('CAPX');
        Assert.IsTrue(P.LookupMode(), 'LookupMode before RunModal');
        Assert.IsFalse(P.Editable(), 'Editable before RunModal');
        Assert.AreEqual('CAPX', P.Caption(), 'Caption before RunModal');
        asserterror P.RunModal();
        Assert.ExpectedError('HERR');
        Assert.AreEqual(0, P.GetG(), 'global');
        Assert.IsFalse(P.LookupMode(), 'LookupMode');
        Assert.IsTrue(P.Editable(), 'Editable');
        Assert.AreEqual('MX Cl CardPart', P.Caption(), 'Caption');
    end;

    [Test]
    [HandlerFunctions('FailListPart')]
    procedure ListPart_HandlerError_ClearsVariable()
    // CLAIM: when RunModal on a ListPart page ends in an error (the ModalPageHandler raises an error), the page variable is cleared.
    var
        P: Page "MX Cl ListPart";
    begin
        P.SetG(5);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('CAPX');
        Assert.IsTrue(P.LookupMode(), 'LookupMode before RunModal');
        Assert.IsFalse(P.Editable(), 'Editable before RunModal');
        Assert.AreEqual('CAPX', P.Caption(), 'Caption before RunModal');
        asserterror P.RunModal();
        Assert.ExpectedError('HERR');
        Assert.AreEqual(0, P.GetG(), 'global');
        Assert.IsFalse(P.LookupMode(), 'LookupMode');
        Assert.IsTrue(P.Editable(), 'Editable');
        Assert.AreEqual('MX Cl ListPart', P.Caption(), 'Caption');
    end;

    [Test]
    [HandlerFunctions('FailHeadlinePart')]
    procedure HeadlinePart_HandlerError_ClearsVariable()
    // CLAIM: when RunModal on a HeadlinePart page ends in an error (the ModalPageHandler raises an error), the page variable is cleared.
    var
        P: Page "MX Cl HeadlinePart";
    begin
        P.SetG(5);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('CAPX');
        Assert.IsTrue(P.LookupMode(), 'LookupMode before RunModal');
        Assert.IsFalse(P.Editable(), 'Editable before RunModal');
        Assert.AreEqual('CAPX', P.Caption(), 'Caption before RunModal');
        asserterror P.RunModal();
        Assert.ExpectedError('HERR');
        Assert.AreEqual(0, P.GetG(), 'global');
        Assert.IsFalse(P.LookupMode(), 'LookupMode');
        Assert.IsTrue(P.Editable(), 'Editable');
        Assert.AreEqual('MX Cl HeadlinePart', P.Caption(), 'Caption');
    end;

    [Test]
    [HandlerFunctions('FailAPI')]
    procedure API_HandlerError_ClearsVariable()
    // CLAIM: when RunModal on a API page ends in an error (the ModalPageHandler raises an error), the page variable is cleared.
    var
        P: Page "MX Cl API";
    begin
        P.SetG(5);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('CAPX');
        Assert.IsTrue(P.LookupMode(), 'LookupMode before RunModal');
        Assert.IsFalse(P.Editable(), 'Editable before RunModal');
        Assert.AreEqual('CAPX', P.Caption(), 'Caption before RunModal');
        asserterror P.RunModal();
        Assert.ExpectedError('HERR');
        Assert.AreEqual(0, P.GetG(), 'global');
        Assert.IsFalse(P.LookupMode(), 'LookupMode');
        Assert.IsTrue(P.Editable(), 'Editable');
        Assert.AreEqual('MX Cl API', P.Caption(), 'Caption');
    end;

    [Test]
    [HandlerFunctions('FailConfigurationDialog')]
    procedure ConfigurationDialog_HandlerError_ClearsVariable()
    // CLAIM: when RunModal on a ConfigurationDialog page ends in an error (the ModalPageHandler raises an error), the page variable is cleared.
    var
        P: Page "MX Cl ConfigurationDialog";
    begin
        P.SetG(5);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('CAPX');
        Assert.IsTrue(P.LookupMode(), 'LookupMode before RunModal');
        Assert.IsFalse(P.Editable(), 'Editable before RunModal');
        Assert.AreEqual('CAPX', P.Caption(), 'Caption before RunModal');
        asserterror P.RunModal();
        Assert.ExpectedError('HERR');
        Assert.AreEqual(0, P.GetG(), 'global');
        Assert.IsFalse(P.LookupMode(), 'LookupMode');
        Assert.IsTrue(P.Editable(), 'Editable');
        Assert.AreEqual('MX Cl ConfigurationDialog', P.Caption(), 'Caption');
    end;

    [Test]
    [HandlerFunctions('FailPromptDialog')]
    procedure PromptDialog_HandlerError_ClearsVariable()
    // CLAIM: when RunModal on a PromptDialog page ends in an error (the ModalPageHandler raises an error), the page variable is cleared.
    var
        P: Page "MX Cl PromptDialog";
    begin
        P.SetG(5);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('CAPX');
        Assert.IsTrue(P.LookupMode(), 'LookupMode before RunModal');
        Assert.IsFalse(P.Editable(), 'Editable before RunModal');
        Assert.AreEqual('CAPX', P.Caption(), 'Caption before RunModal');
        asserterror P.RunModal();
        Assert.ExpectedError('HERR');
        Assert.AreEqual(0, P.GetG(), 'global');
        Assert.IsFalse(P.LookupMode(), 'LookupMode');
        Assert.IsTrue(P.Editable(), 'Editable');
        Assert.AreEqual('MX Cl PromptDialog', P.Caption(), 'Caption');
    end;

    [Test]
    [HandlerFunctions('FailUserControlHost')]
    procedure UserControlHost_HandlerError_ClearsVariable()
    // CLAIM: when RunModal on a UserControlHost page ends in an error (the ModalPageHandler raises an error), the page variable is cleared.
    var
        P: Page "MX Cl UserControlHost";
    begin
        P.SetG(5);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('CAPX');
        Assert.IsTrue(P.LookupMode(), 'LookupMode before RunModal');
        Assert.IsFalse(P.Editable(), 'Editable before RunModal');
        Assert.AreEqual('CAPX', P.Caption(), 'Caption before RunModal');
        asserterror P.RunModal();
        Assert.ExpectedError('HERR');
        Assert.AreEqual(0, P.GetG(), 'global');
        Assert.IsFalse(P.LookupMode(), 'LookupMode');
        Assert.IsTrue(P.Editable(), 'Editable');
        Assert.AreEqual('MX Cl UserControlHost', P.Caption(), 'Caption');
    end;

    [Test]
    procedure RoleCenter_NoModalPageHandler_ClearsVariable()
    // CLAIM: when RunModal on a RoleCenter page ends in an error (no handler is declared and BC raises 'Unhandled UI: ModalPage 55514'), the page variable is cleared.
    var
        P: Page "MX Cl RoleCenter";
    begin
        P.SetG(5);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('CAPX');
        Assert.IsTrue(P.LookupMode(), 'LookupMode before RunModal');
        Assert.IsFalse(P.Editable(), 'Editable before RunModal');
        Assert.AreEqual('CAPX', P.Caption(), 'Caption before RunModal');
        asserterror P.RunModal();
        Assert.ExpectedError('Unhandled UI: ModalPage 55514');
        Assert.AreEqual(0, P.GetG(), 'global');
        Assert.IsFalse(P.LookupMode(), 'LookupMode');
        Assert.IsTrue(P.Editable(), 'Editable');
        Assert.AreEqual('MX Cl RoleCenter', P.Caption(), 'Caption');
    end;

    [Test]
    procedure ReportPreview_NoModalPageHandler_ClearsVariable()
    // CLAIM: when RunModal on a ReportPreview page ends in an error (no handler is declared and BC raises 'Unhandled UI: RequestPage 55516'), the page variable is cleared.
    var
        P: Page "MX Cl ReportPreview";
    begin
        P.SetG(5);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('CAPX');
        Assert.IsTrue(P.LookupMode(), 'LookupMode before RunModal');
        Assert.IsFalse(P.Editable(), 'Editable before RunModal');
        Assert.AreEqual('CAPX', P.Caption(), 'Caption before RunModal');
        asserterror P.RunModal();
        Assert.ExpectedError('Unhandled UI: RequestPage 55516');
        Assert.AreEqual(0, P.GetG(), 'global');
        Assert.IsFalse(P.LookupMode(), 'LookupMode');
        Assert.IsTrue(P.Editable(), 'Editable');
        Assert.AreEqual('MX Cl ReportPreview', P.Caption(), 'Caption');
    end;

    [Test]
    procedure ReportProcessingOnly_NoModalPageHandler_ClearsVariable()
    // CLAIM: when RunModal on a ReportProcessingOnly page ends in an error (no handler is declared and BC raises 'Unhandled UI: RequestPage 55518'), the page variable is cleared.
    var
        P: Page "MX Cl ReportProcessingOnly";
    begin
        P.SetG(5);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('CAPX');
        Assert.IsTrue(P.LookupMode(), 'LookupMode before RunModal');
        Assert.IsFalse(P.Editable(), 'Editable before RunModal');
        Assert.AreEqual('CAPX', P.Caption(), 'Caption before RunModal');
        asserterror P.RunModal();
        Assert.ExpectedError('Unhandled UI: RequestPage 55518');
        Assert.AreEqual(0, P.GetG(), 'global');
        Assert.IsFalse(P.LookupMode(), 'LookupMode');
        Assert.IsTrue(P.Editable(), 'Editable');
        Assert.AreEqual('MX Cl ReportProcessingOnly', P.Caption(), 'Caption');
    end;

    [Test]
    procedure XmlPort_NoModalPageHandler_ClearsVariable()
    // CLAIM: when RunModal on a XmlPort page ends in an error (no handler is declared and BC raises 'Unhandled UI: RequestPage 55520'), the page variable is cleared.
    var
        P: Page "MX Cl XmlPort";
    begin
        P.SetG(5);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('CAPX');
        Assert.IsTrue(P.LookupMode(), 'LookupMode before RunModal');
        Assert.IsFalse(P.Editable(), 'Editable before RunModal');
        Assert.AreEqual('CAPX', P.Caption(), 'Caption before RunModal');
        asserterror P.RunModal();
        Assert.ExpectedError('Unhandled UI: RequestPage 55520');
        Assert.AreEqual(0, P.GetG(), 'global');
        Assert.IsFalse(P.LookupMode(), 'LookupMode');
        Assert.IsTrue(P.Editable(), 'Editable');
        Assert.AreEqual('MX Cl XmlPort', P.Caption(), 'Caption');
    end;

    [Test]
    [HandlerFunctions('CloseCardPart')]
    procedure CardPart_Return_KeepsVariable()
    // CLAIM: a CardPart page variable keeps its page global, Editable and Caption after a RunModal that returns.
    var
        P: Page "MX Cl CardPart";
    begin
        P.SetG(5);
        P.Editable(false);
        P.Caption('CAPX');
        P.RunModal();
        Assert.AreEqual(5, P.GetG(), 'global');
        Assert.IsFalse(P.Editable(), 'Editable');
        Assert.AreEqual('CAPX', P.Caption(), 'Caption');
    end;

    [ModalPageHandler]
    procedure FailCardPart(var TP: TestPage "MX Cl CardPart")
    begin
        Error('HERR');
    end;

    [ModalPageHandler]
    procedure FailListPart(var TP: TestPage "MX Cl ListPart")
    begin
        Error('HERR');
    end;

    [ModalPageHandler]
    procedure FailHeadlinePart(var TP: TestPage "MX Cl HeadlinePart")
    begin
        Error('HERR');
    end;

    [ModalPageHandler]
    procedure FailAPI(var TP: TestPage "MX Cl API")
    begin
        Error('HERR');
    end;

    [ModalPageHandler]
    procedure FailConfigurationDialog(var TP: TestPage "MX Cl ConfigurationDialog")
    begin
        Error('HERR');
    end;

    [ModalPageHandler]
    procedure FailPromptDialog(var TP: TestPage "MX Cl PromptDialog")
    begin
        Error('HERR');
    end;

    [ModalPageHandler]
    procedure FailUserControlHost(var TP: TestPage "MX Cl UserControlHost")
    begin
        Error('HERR');
    end;

    [ModalPageHandler]
    procedure CloseCardPart(var TP: TestPage "MX Cl CardPart")
    begin
        TP.OK().Invoke();
    end;
}
