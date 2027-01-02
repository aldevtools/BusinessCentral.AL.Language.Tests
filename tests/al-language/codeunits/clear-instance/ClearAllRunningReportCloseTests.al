// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the "CARMC..." objects of ClearAllRunningReportCloseObjects.al
// Probe: al-runner pull request 11990, measured on BC 28.5 first, then asserted. BC versions: 27, 28, 29
// Facts: ClearAll() in the request page's OnQueryClosePage that returns true makes the report variable new. Run and
//   RunModal closed by OK then raise "The record is not open."; closed by Cancel, and RunRequestPage closed by OK or
//   Cancel, there is no error. A static Report.Run, Report.RunModal or Report.RunRequestPage goes on.
//   In OnPreDataItem and OnAfterGetRecord of an item, base or reportextension Before/After, every trigger of that
//   group still runs and "The record is not open." comes after the group. A column on the parent or a sibling data item
//   does not change that. CurrReport.Skip in OnPreDataItem is in ClearAllRunningReportRouteTests.al.
//   "r=" is the report variable's number/temporary rows, "num=" and "rows=" are the store's own.
// Left out, measured on BC 28.5, because each ends in a CLR NullReferenceException that asserterror does not catch:
//   ClearAll() in an OnQueryClosePage that returns false, through a report variable, and in OnAfterGetRecord of a
//   nested data item that has a column itself.
// Not measured: a child data item's column; CurrReport.Skip, Break and Quit in reportextension triggers.

codeunit 69783 "CARMRunning Close Tests" implements "CARMClearer"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        CloseStore: Codeunit "CARMCClose Store";
        ItemStore: Codeunit "CARMCItem Store";

    procedure DoClear()
    begin
        ClearAll();
    end;

    // One table row. Not "CARMBase": the fixture-owner check would tie "CARMCtl" to this codeunit through it.
    local procedure OneRow()
    var
        Row: Record "CARMRow";
    begin
        Row.DeleteAll();
        Row."No." := 1;
        Row.Insert();
        Commit();
    end;

    // The request page's OnQueryClosePage returns true; the handler closes the page by OK or Cancel.
    local procedure Close(Route: Text; Cancel: Boolean; Clears: Boolean): Text
    var
        Ctl: Codeunit "CARMCCtl";
    begin
        OneRow();
        Clear(CloseStore);
        Ctl.Start(this);
        Ctl.SetClose(Cancel, true);
        CloseStore.Use();
        if Clears then
            Ctl.Arm('ReqClose');
        asserterror
        begin
            CloseStore.Go(Route);
            Error('returned');
        end;
        Ctl.Add('end:' + GetLastErrorText());
        Ctl.Arm('');
        Ctl.Add('state ' + CloseStore.State());
        exit(Ctl.Read());
    end;

    // One run of a report with data items; ClearAll() in the trigger named Site.
    local procedure Item(Rep: Text; Site: Text): Text
    var
        Ctl: Codeunit "CARMCCtl";
    begin
        OneRow();
        Clear(ItemStore);
        Ctl.Start(this);
        ItemStore.Use(Rep);
        Ctl.Arm(Site);
        asserterror
        begin
            ItemStore.Go(Rep);
            Error('returned');
        end;
        Ctl.Add('end:' + GetLastErrorText());
        Ctl.Arm('');
        Ctl.Add('state ' + ItemStore.State(Rep));
        exit(Ctl.Read());
    end;

    local procedure Check(Actual: Text; Expected: Text)
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('log', Actual);
        O.Expect('log', Expected);
        O.Verify();
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_run_OK()
    begin
        Check(Close('run', false, true),
            'ReqClose=5;ReqClose:cleared;ReqClose:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_run_Cancel()
    begin
        Check(Close('run', true, true),
            'ReqClose=5;ReqClose:cleared;ReqClose:after=5;end:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_runmodal_OK()
    begin
        Check(Close('runmodal', false, true),
            'ReqClose=5;ReqClose:cleared;ReqClose:after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_runmodal_Cancel()
    begin
        Check(Close('runmodal', true, true),
            'ReqClose=5;ReqClose:cleared;ReqClose:after=5;end:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_srun_OK()
    begin
        Check(Close('srun', false, true),
            'ReqClose=0;ReqClose:cleared;ReqClose:after=0;OnPreDataItem=0;OnPostReport=0;end:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_smodal_Cancel()
    begin
        Check(Close('smodal', true, true),
            'ReqClose=0;ReqClose:cleared;ReqClose:after=0;end:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_reqpage_OK()
    begin
        Check(Close('reqpage', false, true),
            'ReqClose=5;ReqClose:cleared;ReqClose:after=5;params:Yes;mid num=0 rows=1 r=0/0;end:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_reqpage_Cancel()
    begin
        Check(Close('reqpage', true, true),
            'ReqClose=5;ReqClose:cleared;ReqClose:after=5;params:No;mid num=0 rows=1 r=0/0;end:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_sreqpage_OK()
    begin
        Check(Close('sreqpage', false, true),
            'ReqClose=0;ReqClose:cleared;ReqClose:after=0;params:Yes;end:returned;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_runmodal_OK_Ctl()
    begin
        Check(Close('runmodal', false, false),
            'ReqClose=5;OnPreDataItem=5;OnPostReport=5;end:returned;state num=3 rows=1 r=5/1;');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_runmodal_Cancel_Ctl()
    begin
        Check(Close('runmodal', true, false),
            'ReqClose=5;end:returned;state num=3 rows=1 r=5/1;');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_reqpage_OK_Ctl()
    begin
        Check(Close('reqpage', false, false),
            'ReqClose=5;params:Yes;mid num=3 rows=1 r=5/1;end:returned;state num=3 rows=1 r=5/1;');
    end;

    [Test]
    [HandlerFunctions('CloseHandler')]
    procedure Close_reqpage_Cancel_Ctl()
    begin
        Check(Close('reqpage', true, false),
            'ReqClose=5;params:No;mid num=3 rows=1 r=5/1;end:returned;state num=3 rows=1 r=5/1;');
    end;

    [Test]
    procedure Item_Inner_ParentColumn_AfterGet()
    begin
        Check(Item('NPC', 'B.After'),
            'B.Pre=5;B.After=5;B.After:cleared;after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Item_Inner_ParentColumn_PreItem()
    begin
        Check(Item('NPC', 'B.Pre'),
            'B.Pre=5;B.Pre:cleared;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Item_Second_SiblingColumn_AfterGet()
    begin
        Check(Item('SB', 'B.After'),
            'B.Pre=5;B.After=5;B.After:cleared;after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Item_First_SiblingColumn_AfterGet()
    begin
        Check(Item('SA', 'A.After'),
            'A.Pre=5;A.After=5;A.After:cleared;after=5;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Item_Inner_ParentColumn_Ctl()
    begin
        Check(Item('NPC', ''),
            'B.Pre=5;B.After=5;end:returned;state num=3 rows=1 r=0/0;');
    end;

    [Test]
    procedure Ext_BeforePreItem()
    begin
        Check(Item('XT', 'X.BeforePre'),
            'X.BeforePre=0;X.BeforePre:cleared;A.Pre=5;X.AfterPre=0;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Ext_BasePreItem()
    begin
        Check(Item('XT', 'A.Pre'),
            'X.BeforePre=0;A.Pre=5;A.Pre:cleared;after=5;X.AfterPre=0;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Ext_AfterPreItem()
    begin
        Check(Item('XT', 'X.AfterPre'),
            'X.BeforePre=0;A.Pre=5;X.AfterPre=0;X.AfterPre:cleared;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Ext_BeforeAfterGet()
    begin
        Check(Item('XT', 'X.BeforeAfter'),
            'X.BeforePre=0;A.Pre=5;X.AfterPre=0;X.BeforeAfter=0;X.BeforeAfter:cleared;A.After=5;X.AfterAfter=0;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Ext_BaseAfterGet()
    begin
        Check(Item('XT', 'A.After'),
            'X.BeforePre=0;A.Pre=5;X.AfterPre=0;X.BeforeAfter=0;A.After=5;A.After:cleared;after=5;X.AfterAfter=0;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Ext_AfterAfterGet()
    begin
        Check(Item('XT', 'X.AfterAfter'),
            'X.BeforePre=0;A.Pre=5;X.AfterPre=0;X.BeforeAfter=0;A.After=5;X.AfterAfter=0;X.AfterAfter:cleared;end:The record is not open.;state num=0 rows=1 r=0/0;');
    end;

    [Test]
    procedure Ext_Ctl()
    begin
        Check(Item('XT', ''),
            'X.BeforePre=0;A.Pre=5;X.AfterPre=0;X.BeforeAfter=0;A.After=5;X.AfterAfter=0;A.Post=5;end:returned;state num=3 rows=1 r=0/0;');
    end;

    [RequestPageHandler]
    procedure CloseHandler(var RequestPage: TestRequestPage "CARMC RQ")
    var
        Ctl: Codeunit "CARMCCtl";
    begin
        if Ctl.UseCancel() then
            RequestPage.Cancel().Invoke()
        else
            RequestPage.OK().Invoke();
    end;
}
