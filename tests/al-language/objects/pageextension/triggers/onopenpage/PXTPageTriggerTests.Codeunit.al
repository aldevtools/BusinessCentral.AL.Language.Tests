// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-extension-object
// Scope: in-scope
// Fixtures used: PXT Row (60654), PXT Log (60655), PXT List (60656), PXT List Ext (60657), Assert (60021)
//
// What a pageextension's page triggers do when the extended page is opened as a TestPage.
// The base page declares none of them, so every entry PXT Log holds came from the extension.

codeunit 60658 "PXT Page Trigger Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        Row: Record "ALT Shape 02";
        LogRec: Record "PXT Log";
    begin
        Row.DeleteAll();
        LogRec.DeleteAll();

        Row.Init();
        Row."No." := 'A';
        Row.Descr := 'Alpha';
        Row.Insert();

        Row.Init();
        Row."No." := 'B';
        Row.Descr := 'Bravo';
        Row.Insert();
    end;

    local procedure CountOf(TriggerName: Text): Integer
    var
        LogRec: Record "PXT Log";
    begin
        LogRec.SetRange("Trigger Name", TriggerName);
        exit(LogRec.Count());
    end;

    // Positive: the extension's OnOpenPage runs, exactly once, on a page that declares none.
    [Test]
    procedure PageextensionOnOpenPageRunsOnceWhenTheExtendedPageOpens()
    var
        PxtList: TestPage "PXT List";
    begin
        Initialize();

        PxtList.OpenView();
        PxtList.Close();

        Assert.AreEqual(1, CountOf('OnOpenPage'),
          'the pageextension''s OnOpenPage must run exactly once for one open of the extended page');
    end;

    // Negative on ORDER, the half a "fires at some point" assertion cannot see: OnOpenPage
    // is raised BEFORE the page's first row is fetched, so entry 1 is OnOpenPage and no
    // OnAfterGetRecord precedes it.
    [Test]
    procedure PageextensionOnOpenPageIsRaisedBeforeTheFirstOnAfterGetRecord()
    var
        LogRec: Record "PXT Log";
        PxtList: TestPage "PXT List";
    begin
        Initialize();

        PxtList.OpenView();
        PxtList.First();
        PxtList.Close();

        LogRec.FindFirst();
        Assert.AreEqual(1, LogRec."Entry No.", 'the first logged raise must be entry 1');
        Assert.AreEqual('OnOpenPage', LogRec."Trigger Name",
          'OnOpenPage must be raised before any OnAfterGetRecord');
    end;
}
