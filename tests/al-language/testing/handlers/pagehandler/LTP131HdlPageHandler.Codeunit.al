// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), P131HandlerFixtures.al (table 73660, page 73663), codeunit 73667
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: a [PageHandler] function whose parameter is a Page (no Response): when Page.Run / Run on the instance reaches it, what it is handed
//        (GetRecord of the record passed with SetRecord, the page's own SetResult and the caller's variable afterwards), and the OnOpenPage count.
// BC versions: 29 (27 and 28 by CI)

codeunit 73667 "LT P131 Hdl PageHandler"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Calls: Text;
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "XA ModVarPT Log";

    [PageHandler]
    procedure NavHandler(var NavPage: Page "LT P131 Nav")
    var
        Rec: Record "ALT Shape 06";
    begin
        Calls += 'nav;';
        NavPage.GetRecord(Rec);
        Calls += 'rec=' + Rec.Name + ';';
        NavPage.SetResult(5);
    end;

    [Test]
    [HandlerFunctions('NavHandler')]
    procedure P131_PageHandler_PageParam_InstanceRun()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "ALT Shape 06";
        Nav: Page "LT P131 Nav";
    begin
        Calls := '';
        Rec.DeleteAll();
        Rec.Id := 1;
        Rec.Name := 'one';
        Rec.Insert();
        Nav.SetRecord(Rec);
        Nav.Run();
        Observer.Observe('calls', Calls);
        Observer.Observe('result', Format(Nav.GetResult()));
        Observer.Observe('opened', Format(Nav.GetOpened()));
        Observer.Expect('calls', 'nav;rec=one;');
        Observer.Expect('result', '0');
        Observer.Expect('opened', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NavHandler')]
    procedure P131_PageHandler_PageParam_StaticRun()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "ALT Shape 06";
    begin
        Calls := 'nav;rec=one;'; // what the calls of the test before leave, which the expected value below includes
        Rec.DeleteAll();
        Rec.Id := 2;
        Rec.Name := 'two';
        Rec.Insert();
        Page.Run(Page::"LT P131 Nav", Rec);
        Observer.Observe('calls', Calls);
        Observer.Expect('calls', 'nav;rec=one;nav;rec=two;');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Row.DeleteAll();
        Log.Take();
    end;

    local procedure InsertRow(var Row: Record "XA ModVarPT Row")
    begin
        Row.Init();
        Row."No." := 'ROW';
        Row.Insert();
        Row.SetRecFilter();
    end;

    // ---- A Card run by AL code and answered by a handler (the Card with OpenEdit: pages/extensions/W2ExtModify.al) ----

    [Test]
    [HandlerFunctions('CardPageHandler')]
    procedure ModifyVariableControl_Card_PageHandlerRunWithRecord_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.Run(Page::"PAG ModVarPT Card", Row);
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('set month', 'ext.before.ViewBy(Month);page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [PageHandler]
    procedure CardPageHandler(var P: TestPage "PAG ModVarPT Card")
    begin
        Observer.Observe('open', Log.Take());
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
    end;
}
