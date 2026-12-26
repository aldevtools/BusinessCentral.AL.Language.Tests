// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: PRFFixtures.al, "Probe Observer"
// Facts: what CurrReport.Quit, Break and Skip in OnPreRendering do. A direct Break or Skip, and a nested one that
// acts on the calling OnPreRendering, end the test with a CLR exception on BC and are not asserted here.
// Every expected value was observed on a local BC 28.5 service tier with a standalone app.
codeunit 69606 "PRF Flow Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PRF Log";

    [Test]
    procedure FlowQuitStmt_Base()
    begin
        ClearLastError();
        Flow('direct stmt', 69630, 0, 1, 0, false);
        Observer.Expect('direct stmt', 'done data=false text= code= log=pre;row 1;row 2;row 3;r0;flow 1;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowQuitUsed_Base()
    begin
        ClearLastError();
        Flow('direct used', 69630, 0, 1, 0, true);
        Observer.Expect('direct used', 'returned false data=false text= code= log=pre;row 1;row 2;row 3;r0;flow 1;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowQuitRun_Base()
    begin
        ClearLastError();
        RunFlow(0, 1);
        Observer.Expect('run', 'done text= code= log=pre;r0;flow 1;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowNestedQuit_Base_prereport()
    begin
        ClearLastError();
        Flow('nested', 69632, 0, 1, 1, false);
        Observer.Expect('nested', 'done data=true text= code= log=outer pre;pre;row 1;row 2;row 3;r0;flow 1;inner back data=false;outer row 1;outer row done;outer row 2;outer row done;outer render;outer render done;outer post;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowNestedQuit_Base_row()
    begin
        ClearLastError();
        Flow('nested', 69632, 0, 1, 2, false);
        Observer.Expect('nested', 'done data=true text= code= log=outer pre;outer row 1;pre;row 1;row 2;row 3;r0;flow 1;inner back data=false;outer row done;outer row 2;pre;row 1;row 2;row 3;r0;flow 1;inner back data=false;outer row done;outer render;outer render done;outer post;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowNestedQuit_Base_prerendering()
    begin
        ClearLastError();
        Flow('nested', 69632, 0, 1, 3, false);
        Observer.Expect('nested', 'done data=true text= code= log=outer pre;outer row 1;outer row done;outer row 2;outer row done;outer render;pre;row 1;row 2;row 3;r0;flow 1;inner back data=false;outer render done;outer post;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowNestedBreak_Base_prereport()
    begin
        ClearLastError();
        Flow('nested', 69632, 0, 2, 1, false);
        Observer.Expect('nested', 'done data=true text= code= log=outer pre;pre;row 1;row 2;row 3;r0;flow 2;outer row 1;outer row done;outer row 2;outer row done;outer render;outer render done;outer post;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowNestedBreak_Base_row()
    begin
        ClearLastError();
        Flow('nested', 69632, 0, 2, 2, false);
        Observer.Expect('nested', 'done data=true text= code= log=outer pre;outer row 1;pre;row 1;row 2;row 3;r0;flow 2;outer render;outer render done;outer post;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowNestedSkip_Base_prereport()
    begin
        ClearLastError();
        Flow('nested', 69632, 0, 3, 1, false);
        Observer.Expect('nested', 'done data=true text= code= log=outer pre;pre;row 1;row 2;row 3;r0;flow 3;outer row 1;outer row done;outer row 2;outer row done;outer render;outer render done;outer post;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowNestedSkip_Base_row()
    begin
        ClearLastError();
        Flow('nested', 69632, 0, 3, 2, false);
        Observer.Expect('nested', 'done data=true text= code= log=outer pre;outer row 1;pre;row 1;row 2;row 3;r0;flow 3;outer row 2;pre;row 1;row 2;row 3;r0;flow 3;outer render;outer render done;outer post;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowQuitStmt_Ext1()
    begin
        ClearLastError();
        Flow('direct stmt', 69630, 1, 1, 0, false);
        Observer.Expect('direct stmt', 'done data=false text= code= log=pre;row 1;row 2;row 3;r0;base end;r1;flow 1;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowQuitUsed_Ext1()
    begin
        ClearLastError();
        Flow('direct used', 69630, 1, 1, 0, true);
        Observer.Expect('direct used', 'returned false data=false text= code= log=pre;row 1;row 2;row 3;r0;base end;r1;flow 1;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowQuitRun_Ext1()
    begin
        ClearLastError();
        RunFlow(1, 1);
        Observer.Expect('run', 'done text= code= log=pre;r0;base end;r1;flow 1;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowNestedQuit_Ext1_prereport()
    begin
        ClearLastError();
        Flow('nested', 69632, 1, 1, 1, false);
        Observer.Expect('nested', 'done data=true text= code= log=outer pre;pre;row 1;row 2;row 3;r0;base end;r1;flow 1;inner back data=false;outer row 1;outer row done;outer row 2;outer row done;outer render;outer render done;outer post;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowNestedQuit_Ext1_row()
    begin
        ClearLastError();
        Flow('nested', 69632, 1, 1, 2, false);
        Observer.Expect('nested', 'done data=true text= code= log=outer pre;outer row 1;pre;row 1;row 2;row 3;r0;base end;r1;flow 1;inner back data=false;outer row done;outer row 2;pre;row 1;row 2;row 3;r0;base end;r1;flow 1;inner back data=false;outer row done;outer render;outer render done;outer post;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowNestedQuit_Ext1_prerendering()
    begin
        ClearLastError();
        Flow('nested', 69632, 1, 1, 3, false);
        Observer.Expect('nested', 'done data=true text= code= log=outer pre;outer row 1;outer row done;outer row 2;outer row done;outer render;pre;row 1;row 2;row 3;r0;base end;r1;flow 1;inner back data=false;outer render done;outer post;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowNestedBreak_Ext1_prereport()
    begin
        ClearLastError();
        Flow('nested', 69632, 1, 2, 1, false);
        Observer.Expect('nested', 'done data=true text= code= log=outer pre;pre;row 1;row 2;row 3;r0;base end;r1;flow 2;outer row 1;outer row done;outer row 2;outer row done;outer render;outer render done;outer post;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowNestedBreak_Ext1_row()
    begin
        ClearLastError();
        Flow('nested', 69632, 1, 2, 2, false);
        Observer.Expect('nested', 'done data=true text= code= log=outer pre;outer row 1;pre;row 1;row 2;row 3;r0;base end;r1;flow 2;outer render;outer render done;outer post;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowNestedSkip_Ext1_prereport()
    begin
        ClearLastError();
        Flow('nested', 69632, 1, 3, 1, false);
        Observer.Expect('nested', 'done data=true text= code= log=outer pre;pre;row 1;row 2;row 3;r0;base end;r1;flow 3;outer row 1;outer row done;outer row 2;outer row done;outer render;outer render done;outer post;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowNestedSkip_Ext1_row()
    begin
        ClearLastError();
        Flow('nested', 69632, 1, 3, 2, false);
        Observer.Expect('nested', 'done data=true text= code= log=outer pre;outer row 1;pre;row 1;row 2;row 3;r0;base end;r1;flow 3;outer row 2;pre;row 1;row 2;row 3;r0;base end;r1;flow 3;outer render;outer render done;outer post;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowQuitStmt_Ext2()
    begin
        ClearLastError();
        Flow('direct stmt', 69630, 2, 1, 0, false);
        Observer.Expect('direct stmt', 'done data=false text= code= log=pre;row 1;row 2;row 3;r0;base end;r1;end 1;r2;flow 1;');
        Observer.Verify();
    end;

    [Test]
    procedure FlowQuitUsed_Ext2()
    begin
        ClearLastError();
        Flow('direct used', 69630, 2, 1, 0, true);
        Observer.Expect('direct used', 'returned false data=false text= code= log=pre;row 1;row 2;row 3;r0;base end;r1;end 1;r2;flow 1;');
        Observer.Verify();
    end;

    local procedure Invoke(ReportId: Integer; Fmt: ReportFormat; Used: Boolean): Text
    var
        Blob: Codeunit System.Utilities."Temp Blob";
        Out: OutStream;
        Answer: Text;
        Returned: Boolean;
    begin
        ClearLastError();
        Commit();
        Blob.CreateOutStream(Out);
        if Used then begin
            if TryUsed(ReportId, Fmt, Out, Returned) then
                Answer := 'returned ' + Format(Returned, 0, 9)
            else
                Answer := 'raised';
        end else
            if TryStatement(ReportId, Fmt, Out) then
                Answer := 'done'
            else
                Answer := 'raised';
        Answer += ' data=' + Format(Blob.HasValue(), 0, 9) + ' text=' + GetLastErrorText() + ' code=' + GetLastErrorCode();
        ClearLastError();
        exit(Answer);
    end;

    [TryFunction]
    local procedure TryStatement(ReportId: Integer; Fmt: ReportFormat; var Out: OutStream)
    begin
        Report.SaveAs(ReportId, '', Fmt, Out);
    end;

    [TryFunction]
    local procedure TryUsed(ReportId: Integer; Fmt: ReportFormat; var Out: OutStream; var Returned: Boolean)
    begin
        Returned := Report.SaveAs(ReportId, '', Fmt, Out);
    end;

    local procedure Flow(Name: Text; ReportId: Integer; Who: Integer; Kind: Integer; Nest: Integer; Used: Boolean)
    var
        Answer: Text;
    begin
        Log.Init();
        Log.SetFlow(Who, Kind);
        Log.SetNest(Nest);
        Answer := Invoke(ReportId, ReportFormat::Xml, Used);
        Observer.Observe(Name, Answer + ' log=' + Log.Take());
    end;

    local procedure RunFlow(Who: Integer; Kind: Integer)
    var
        Answer: Text;
    begin
        Log.Init();
        Log.SetFlow(Who, Kind);
        ClearLastError();
        Commit();
        if TryRun() then
            Answer := 'done'
        else
            Answer := 'raised';
        Observer.Observe('run', Answer + ' text=' + GetLastErrorText() + ' code=' + GetLastErrorCode() + ' log=' + Log.Take());
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.Run(69631);
    end;
}
