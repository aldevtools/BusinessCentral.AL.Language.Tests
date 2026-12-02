// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: tables and helper of PnH1Fix.al; SingleInstance log 70620 is used only by test codeunit 70629
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Probes-needed rows: Report | Reportextension: OnPreReport/OnPostReport after the base's, modify(Item) triggers around the base trigger, an item added with
// addlast(Item) (not pinned: it runs after the parent's own nested items and after OnAfterAfterGetRecord; the extension's views before the base OnPreReport);
// a reportextension that declares a procedure and a global, the other modify triggers, Skip/Break/Quit inside them, a second reportextension of the same report.
// BC versions: 29 (27 and 28 by CI)

codeunit 56690 "LT PnH Ext Tests Break"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT PnH Ext Log";
        Helper: Codeunit "LT PnH Helper";

    local procedure Start()
    begin
        Helper.Seed();
        L.Take();
        L.SetMode('');
    end;

    [Test]
    procedure One_Extension_SkipBreakQuit_InModifyTriggers()
    var
        Observer: Codeunit "Probe Observer";
        Modes: List of [Text];
        Mode: Text;
    begin
        Start();
        Modes.Add('SkipBefore');
        Modes.Add('BreakBefore');
        Modes.Add('QuitBefore');
        Modes.Add('SkipAfter');
        Modes.Add('BreakAfter');
        Modes.Add('QuitAfter');
        foreach Mode in Modes do begin
            L.SetMode(Mode);
            Report.Run(Report::"LT PnH ExtBase");
            Observer.Observe(Mode, L.Take());
        end;
        L.SetMode('');
        Observer.Expect('SkipBefore', 'base init;base pre filters=[];ext pre global=1 filters=[];ext before pre;base row pre filters=[];ext after pre;ext before get 1;base row 1;ext after get 1;base child pre;base child 10;base child 11;base child post;ext child pre;ext child 10;ext child 11;ext child post;ext before get 2;base row 2;ext after get 2;ext before get 3;base row 3;ext after get 3;base child pre;base child 13;base child post;ext child pre;ext child 13;ext child post;ext before post;base row post;ext after post;base post;ext post global=1;');
        Observer.Expect('BreakBefore', 'base init;base pre filters=[];ext pre global=1 filters=[];ext before pre;base row pre filters=[];ext after pre;ext before get 1;base row 1;ext after get 1;base child pre;base child 10;base child 11;base child post;ext child pre;ext child 10;ext child 11;ext child post;ext before get 2;base row 2;ext after get 2;ext before post;base row post;ext after post;base post;ext post global=1;');
        Observer.Expect('QuitBefore', 'base init;base pre filters=[];ext pre global=1 filters=[];ext before pre;base row pre filters=[];ext after pre;ext before get 1;base row 1;ext after get 1;base child pre;base child 10;base child 11;base child post;ext child pre;ext child 10;ext child 11;ext child post;ext before get 2;');
        Observer.Expect('SkipAfter', 'base init;base pre filters=[];ext pre global=1 filters=[];ext before pre;base row pre filters=[];ext after pre;ext before get 1;base row 1;ext after get 1;base child pre;base child 10;base child 11;base child post;ext child pre;ext child 10;ext child 11;ext child post;ext before get 2;base row 2;ext after get 2;ext before get 3;base row 3;ext after get 3;base child pre;base child 13;base child post;ext child pre;ext child 13;ext child post;ext before post;base row post;ext after post;base post;ext post global=1;');
        Observer.Expect('BreakAfter', 'base init;base pre filters=[];ext pre global=1 filters=[];ext before pre;base row pre filters=[];ext after pre;ext before get 1;base row 1;ext after get 1;base child pre;base child 10;base child 11;base child post;ext child pre;ext child 10;ext child 11;ext child post;ext before get 2;base row 2;ext after get 2;ext before post;base row post;ext after post;base post;ext post global=1;');
        Observer.Expect('QuitAfter', 'base init;base pre filters=[];ext pre global=1 filters=[];ext before pre;base row pre filters=[];ext after pre;ext before get 1;base row 1;ext after get 1;base child pre;base child 10;base child 11;base child post;ext child pre;ext child 10;ext child 11;ext child post;ext before get 2;base row 2;ext after get 2;');
        Observer.Verify();
    end;
}
