// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own pages 81880-81886, page extensions 81881-81887, codeunit 81890 (ImplicitCreationObjects.al)
// Probe: corpus issue 673 item 6 (al-runtime-rs #297). Every literal asserted below is what BC 27.5, 28.5 and 29.0 produced in the corpus CI.
// Facts: a page extension adds actions to the implicit Creation area (and Processing, Navigation, Reporting) of pages that declare no actions or only area(Processing): List with a temporary Integer source and Worksheet (a ListPart has no implicit Creation area: must-not-compile case 1360); does a TestPage open with OpenView, OpenEdit and OpenNew, and do the added actions run with Invoke (Visible, Enabled, the OnAction log).
// BC versions: 27+

codeunit 56412 "LT BL Implicit Creati OpenEdit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure List_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT BL Creation Log";
        Pg: TestPage "LT BL Creation List";
    begin
        Log.Take();
        Pg.OpenEdit();
        Observer.Observe('OpenEdit ProbeAction visible', Format(Pg.ProbeAction.Visible()));
        Observer.Observe('OpenEdit ProbeAction enabled', Format(Pg.ProbeAction.Enabled()));
        Pg.ProbeAction.Invoke();
        Observer.Observe('OpenEdit log', Log.Take());
        Pg.Close();
        Observer.Expect('OpenEdit ProbeAction visible', 'Yes');
        Observer.Expect('OpenEdit ProbeAction enabled', 'Yes');
        Observer.Expect('OpenEdit log', 'ProbeAction;');
        Observer.Verify();
    end;

    [Test]
    procedure Areas_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT BL Creation Log";
        Pg: TestPage "LT BL Creation Areas";
    begin
        Log.Take();
        Pg.OpenEdit();
        Observer.Observe('OpenEdit CreFirst visible', Format(Pg.CreFirst.Visible()));
        Observer.Observe('OpenEdit CreFirst enabled', Format(Pg.CreFirst.Enabled()));
        Pg.CreFirst.Invoke();
        Observer.Observe('OpenEdit ProcLast visible', Format(Pg.ProcLast.Visible()));
        Observer.Observe('OpenEdit ProcLast enabled', Format(Pg.ProcLast.Enabled()));
        Pg.ProcLast.Invoke();
        Observer.Observe('OpenEdit NavFirst visible', Format(Pg.NavFirst.Visible()));
        Observer.Observe('OpenEdit NavFirst enabled', Format(Pg.NavFirst.Enabled()));
        Pg.NavFirst.Invoke();
        Observer.Observe('OpenEdit RepLast visible', Format(Pg.RepLast.Visible()));
        Observer.Observe('OpenEdit RepLast enabled', Format(Pg.RepLast.Enabled()));
        Pg.RepLast.Invoke();
        Observer.Observe('OpenEdit log', Log.Take());
        Pg.Close();
        Observer.Expect('OpenEdit CreFirst visible', 'Yes');
        Observer.Expect('OpenEdit CreFirst enabled', 'Yes');
        Observer.Expect('OpenEdit ProcLast visible', 'Yes');
        Observer.Expect('OpenEdit ProcLast enabled', 'Yes');
        Observer.Expect('OpenEdit NavFirst visible', 'Yes');
        Observer.Expect('OpenEdit NavFirst enabled', 'Yes');
        Observer.Expect('OpenEdit RepLast visible', 'Yes');
        Observer.Expect('OpenEdit RepLast enabled', 'Yes');
        Observer.Expect('OpenEdit log', 'CreFirst;ProcLast;NavFirst;RepLast;');
        Observer.Verify();
    end;

    [Test]
    procedure ProcOnly_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT BL Creation Log";
        Pg: TestPage "LT BL Creation Proc Only";
    begin
        Log.Take();
        Pg.OpenEdit();
        Observer.Observe('OpenEdit BaseProc visible', Format(Pg.BaseProc.Visible()));
        Observer.Observe('OpenEdit BaseProc enabled', Format(Pg.BaseProc.Enabled()));
        Pg.BaseProc.Invoke();
        Observer.Observe('OpenEdit CreLast visible', Format(Pg.CreLast.Visible()));
        Observer.Observe('OpenEdit CreLast enabled', Format(Pg.CreLast.Enabled()));
        Pg.CreLast.Invoke();
        Observer.Observe('OpenEdit log', Log.Take());
        Pg.Close();
        Observer.Expect('OpenEdit BaseProc visible', 'Yes');
        Observer.Expect('OpenEdit BaseProc enabled', 'Yes');
        Observer.Expect('OpenEdit CreLast visible', 'Yes');
        Observer.Expect('OpenEdit CreLast enabled', 'Yes');
        Observer.Expect('OpenEdit log', 'BaseProc;CreLast;');
        Observer.Verify();
    end;

    [Test]
    procedure Worksheet_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT BL Creation Log";
        Pg: TestPage "LT BL Creation Worksheet";
    begin
        Log.Take();
        Pg.OpenEdit();
        Observer.Observe('OpenEdit WsCreLast visible', Format(Pg.WsCreLast.Visible()));
        Observer.Observe('OpenEdit WsCreLast enabled', Format(Pg.WsCreLast.Enabled()));
        Pg.WsCreLast.Invoke();
        Observer.Observe('OpenEdit log', Log.Take());
        Pg.Close();
        Observer.Expect('OpenEdit WsCreLast visible', 'Yes');
        Observer.Expect('OpenEdit WsCreLast enabled', 'Yes');
        Observer.Expect('OpenEdit log', 'WsCreLast;');
        Observer.Verify();
    end;
}
