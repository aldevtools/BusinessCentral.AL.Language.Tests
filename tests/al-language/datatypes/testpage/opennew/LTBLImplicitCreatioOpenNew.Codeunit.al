// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own pages 81880-81886, page extensions 81881-81887, codeunit 81890 (ImplicitCreationObjects.al)
// Probe: corpus issue 673 item 6 (al-runtime-rs #297). Every literal asserted below is what BC 27.5, 28.5 and 29.0 produced in the corpus CI.
// Facts: a page extension adds actions to the implicit Creation area (and Processing, Navigation, Reporting) of pages that declare no actions or only area(Processing): List with a temporary Integer source and Worksheet (a ListPart has no implicit Creation area: must-not-compile case 1360); does a TestPage open with OpenView, OpenEdit and OpenNew, and do the added actions run with Invoke (Visible, Enabled, the OnAction log).
// BC versions: 27+

codeunit 56413 "LT BL Implicit Creatio OpenNew"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure List_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT BL Creation Log";
        Pg: TestPage "LT BL Creation List";
    begin
        Log.Take();
        Pg.OpenNew();
        Observer.Observe('OpenNew ProbeAction visible', Format(Pg.ProbeAction.Visible()));
        Observer.Observe('OpenNew ProbeAction enabled', Format(Pg.ProbeAction.Enabled()));
        Pg.ProbeAction.Invoke();
        Observer.Observe('OpenNew log', Log.Take());
        Pg.Close();
        Observer.Expect('OpenNew ProbeAction visible', 'Yes');
        Observer.Expect('OpenNew ProbeAction enabled', 'Yes');
        Observer.Expect('OpenNew log', 'ProbeAction;');
        Observer.Verify();
    end;

    [Test]
    procedure Areas_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT BL Creation Log";
        Pg: TestPage "LT BL Creation Areas";
    begin
        Log.Take();
        Pg.OpenNew();
        Observer.Observe('OpenNew CreFirst visible', Format(Pg.CreFirst.Visible()));
        Observer.Observe('OpenNew CreFirst enabled', Format(Pg.CreFirst.Enabled()));
        Pg.CreFirst.Invoke();
        Observer.Observe('OpenNew ProcLast visible', Format(Pg.ProcLast.Visible()));
        Observer.Observe('OpenNew ProcLast enabled', Format(Pg.ProcLast.Enabled()));
        Pg.ProcLast.Invoke();
        Observer.Observe('OpenNew NavFirst visible', Format(Pg.NavFirst.Visible()));
        Observer.Observe('OpenNew NavFirst enabled', Format(Pg.NavFirst.Enabled()));
        Pg.NavFirst.Invoke();
        Observer.Observe('OpenNew RepLast visible', Format(Pg.RepLast.Visible()));
        Observer.Observe('OpenNew RepLast enabled', Format(Pg.RepLast.Enabled()));
        Pg.RepLast.Invoke();
        Observer.Observe('OpenNew log', Log.Take());
        Pg.Close();
        Observer.Expect('OpenNew CreFirst visible', 'Yes');
        Observer.Expect('OpenNew CreFirst enabled', 'Yes');
        Observer.Expect('OpenNew ProcLast visible', 'Yes');
        Observer.Expect('OpenNew ProcLast enabled', 'Yes');
        Observer.Expect('OpenNew NavFirst visible', 'Yes');
        Observer.Expect('OpenNew NavFirst enabled', 'Yes');
        Observer.Expect('OpenNew RepLast visible', 'Yes');
        Observer.Expect('OpenNew RepLast enabled', 'Yes');
        Observer.Expect('OpenNew log', 'CreFirst;ProcLast;NavFirst;RepLast;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcOnly_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT BL Creation Log";
        Pg: TestPage "LT BL Creation Proc Only";
    begin
        Log.Take();
        Pg.OpenNew();
        Observer.Observe('OpenNew BaseProc visible', Format(Pg.BaseProc.Visible()));
        Observer.Observe('OpenNew BaseProc enabled', Format(Pg.BaseProc.Enabled()));
        Pg.BaseProc.Invoke();
        Observer.Observe('OpenNew CreLast visible', Format(Pg.CreLast.Visible()));
        Observer.Observe('OpenNew CreLast enabled', Format(Pg.CreLast.Enabled()));
        Pg.CreLast.Invoke();
        Observer.Observe('OpenNew log', Log.Take());
        Pg.Close();
        Observer.Expect('OpenNew BaseProc visible', 'Yes');
        Observer.Expect('OpenNew BaseProc enabled', 'Yes');
        Observer.Expect('OpenNew CreLast visible', 'Yes');
        Observer.Expect('OpenNew CreLast enabled', 'Yes');
        Observer.Expect('OpenNew log', 'BaseProc;CreLast;');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT BL Creation Worksheet";
    begin
        asserterror Pg.OpenNew();
        Observer.ObserveError('OpenNew');
        Observer.Expect('OpenNew|text', 'The view mode ''Create'' is not supported by the page ID ''81886''.');
        Observer.Expect('OpenNew|code', 'NotSupportedPageViewMode');
        Observer.Verify();
    end;
}
