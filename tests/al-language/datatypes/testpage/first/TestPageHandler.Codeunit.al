// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-first-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALT List Page (60016)

codeunit 60115 "Test Page Handler"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    // ── TestPage ───────────────────────────────────────────────────────

    [Test]
    procedure Page_TestPage_Open_FindsFirstRecord()
    var
        ListPage: TestPage "ALT List Page";
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Integer Field" := 99;
        Rec.Insert();
        ListPage.OpenView();
        Assert.IsTrue(ListPage.First(), 'TestPage must navigate to first record');
        Assert.AreEqual('1', ListPage."Entry No.".Value(), 'First record must be entry 1');
        ListPage.Close();
    end;

    [Test]
    procedure Page_TestPage_First_ReturnsTrue_WhenRecordsExist()
    var
        ListPage: TestPage "ALT List Page";
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Integer Field" := 50;
        Rec.Insert();
        ListPage.OpenView();
        Assert.IsTrue(ListPage.First(), 'TestPage.First() must return true when records exist');
        ListPage.Close();
    end;

    [Test]
    procedure Page_TestPage_Next_AdvancesToSecond()
    var
        ListPage: TestPage "ALT List Page";
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Integer Field" := 10;
        Rec.Insert();
        Rec."Entry No." := 2;
        Rec."Integer Field" := 20;
        Rec.Insert();
        ListPage.OpenView();
        ListPage.First();
        ListPage.Next();
        Assert.AreEqual('2', ListPage."Entry No.".Value(), 'After Next(), current record must be entry 2');
        ListPage.Close();
    end;

    [Test]
    procedure Page_TestPage_Last_ReturnsLastRecord()
    var
        ListPage: TestPage "ALT List Page";
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Integer Field" := 10;
        Rec.Insert();
        Rec."Entry No." := 2;
        Rec."Integer Field" := 20;
        Rec.Insert();
        Rec."Entry No." := 3;
        Rec."Integer Field" := 30;
        Rec.Insert();
        ListPage.OpenView();
        ListPage.Last();
        Assert.AreEqual('3', ListPage."Entry No.".Value(), 'After Last(), current record must be entry 3');
        ListPage.Close();
    end;

    [Test]
    procedure Page_TestPage_Close_DoesNotThrow()
    var
        ListPage: TestPage "ALT List Page";
        Rec: Record "ALT Universal";
    begin
        Initialize();
        Rec."Entry No." := 1;
        Rec."Integer Field" := 5;
        Rec.Insert();
        ListPage.OpenView();
        ListPage.Close();
        Assert.IsTrue(true, 'TestPage.Close() must not throw');
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    local procedure Seed()
    var
        Item: Record "LT PnG Item";
    begin
        Item.DeleteAll();
        Item."No." := 'F1';
        Item.Name := 'Cc';
        Item.Qty := 30;
        Item.Insert();
        Item."No." := 'F2';
        Item.Name := 'Aa';
        Item.Qty := 20;
        Item.Insert();
        Item."No." := 'F3';
        Item.Name := 'Bb';
        Item.Qty := 10;
        Item.Insert();
    end;

    [Test]
    procedure FilterChangeMovesToFirstMatch()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT PnG Log";
        List: TestPage "LT PnG List";
    begin
        Seed();
        List.OpenView();
        List.GoToKey('F3');
        Observer.Observe('before', List.NoCtl.Value());
        Log.Reset();
        List.Filter.SetFilter(Qty, '>=20');
        Observer.Observe('after-filter', List.NoCtl.Value());
        Observer.Observe('log', Log.Dump());
        List.Filter.SetFilter(Qty, '');
        Observer.Observe('after-clear', List.NoCtl.Value());
        List.Filter.SetCurrentKey(Qty);
        Observer.Observe('after-key', List.NoCtl.Value());
        List.GoToKey('F1');
        List.Filter.Ascending(false);
        Observer.Observe('after-descending', List.NoCtl.Value());
        List.Close();
        Observer.Expect('before', 'F3');
        Observer.Expect('after-filter', 'F1');
        Observer.Expect('log', 'List.AGR(F1,Cc);List.AGR(F2,Aa);List.AGR(F1,Cc);List.AGR(F1,Cc);List.AGCR(F1,F3)');
        Observer.Expect('after-clear', 'F1');
        Observer.Expect('after-key', 'F3');
        Observer.Expect('after-descending', 'F1');
        Observer.Verify();
    end;
}
