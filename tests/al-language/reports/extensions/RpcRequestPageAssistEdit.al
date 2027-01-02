// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects in RpcRequestPageAssistEditObjects.al and RpcRequestPageCloseObjects.al
// local object: the reports, extensions and log are under test.
// Probe (al-runner issue 10580): which OnAfterGetCurrRecord triggers of a report request page run again after AssistEdit, Lookup and
//   DrillDown of a control: the report alone, an extension alone, both; with and without a source table.
// What BC showed: the triggers run again after AssistEdit only (the report's, then the extension's). Lookup and DrillDown run none
//   again. A source table changes nothing. BC 27.5 never runs the extension's trigger when the report declares none (28.5 runs it
//   after the open and after AssistEdit).
// BC versions: measured on 27.5 and 28.5. 29.0 and 28.0 not measured. Standalone run, not yet run in this form.

codeunit 62057 "RPC Assist Edit Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RPC Log";
        Observer: Codeunit "Probe Observer";

    local procedure Start(Ending: Text)
    var
        Src: Record "RPC Src";
    begin
        Src.DeleteAll();
        Src."No." := 'A';
        Src.Insert();
        Commit();
        Log.Reset('', Ending);
        ClearLastError();
    end;

    local procedure Check(Entries: Text)
    begin
        Observer.ObserveError('run');
        Observer.Observe('log', Log.Take());
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('log', Entries);
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRunModal(ReportId: Integer)
    begin
        Report.RunModal(ReportId);
    end;

    [Test]
    [HandlerFunctions('HQ0N0')]
    procedure AssistEdit_NoTrigger_NoExt()
    begin
        Start('ASSIST');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q0N0")));
        Check('bopen;h;[;assist;];hend;row;');
    end;

    [Test]
    [HandlerFunctions('HQ0N1')]
    procedure AssistEdit_NoTrigger_NoExt_SourceTable()
    begin
        Start('ASSIST');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q0N1")));
        Check('bopen;h;[;assist;];hend;row;');
    end;

    [Test]
    [HandlerFunctions('HQ0O0')]
    procedure AssistEdit_NoTrigger_Ext()
    begin
        Start('ASSIST');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q0O0")));
        Check('bopen;eopen;h;[;assist;];hend;row;erow;');
    end;

    [Test]
    [HandlerFunctions('HQ0O1')]
    procedure AssistEdit_NoTrigger_Ext_SourceTable()
    begin
        Start('ASSIST');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q0O1")));
        Check('bopen;eopen;h;[;assist;];hend;row;erow;');
    end;

    [Test]
    [HandlerFunctions('HQ0G0')]
    procedure AssistEdit_ExtTriggerOnly()
    begin
        Start('ASSIST');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q0G0")));
#if BC28PLUS
        Check('bopen;eopen;eag;h;[;assist;eag;];hend;row;erow;');
#else
        Check('bopen;eopen;h;[;assist;];hend;row;erow;');
#endif
    end;

    [Test]
    [HandlerFunctions('HQ0G1')]
    procedure AssistEdit_ExtTriggerOnly_SourceTable()
    begin
        Start('ASSIST');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q0G1")));
#if BC28PLUS
        Check('bopen;eopen;eag;h;[;assist;eag;];hend;row;erow;');
#else
        Check('bopen;eopen;h;[;assist;];hend;row;erow;');
#endif
    end;

    [Test]
    [HandlerFunctions('HQ1N0')]
    procedure AssistEdit_ReportTrigger_NoExt()
    begin
        Start('ASSIST');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q1N0")));
        Check('bopen;bag;h;[;assist;bag;];hend;row;');
    end;

    // Measured on 27.5, 28.5 and 29.0: the report's trigger runs again under an extension without a request page trigger.
    [Test]
    [HandlerFunctions('HQ1A0')]
    procedure AssistEdit_ReportTrigger_ExtAddsControlOnly()
    begin
        Start('ASSIST');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q1A0")));
        Check('bopen;bag;h;[;assist;bag;];hend;row;');
    end;

    [Test]
    [HandlerFunctions('HQ1B0')]
    procedure AssistEdit_ReportTrigger_ExtLeavesRequestPage()
    begin
        Start('ASSIST');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q1B0")));
        Check('bopen;bag;h;[;assist;bag;];hend;row;');
    end;

    [Test]
    [HandlerFunctions('HQ1N1')]
    procedure AssistEdit_ReportTrigger_NoExt_SourceTable()
    begin
        Start('ASSIST');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q1N1")));
        Check('bopen;bag;h;[;assist;bag;];hend;row;');
    end;

    [Test]
    [HandlerFunctions('HQ1O0')]
    procedure AssistEdit_ReportTrigger_Ext()
    begin
        Start('ASSIST');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q1O0")));
        Check('bopen;eopen;bag;h;[;assist;bag;];hend;row;erow;');
    end;

    [Test]
    [HandlerFunctions('HQ1O1')]
    procedure AssistEdit_ReportTrigger_Ext_SourceTable()
    begin
        Start('ASSIST');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q1O1")));
        Check('bopen;eopen;bag;h;[;assist;bag;];hend;row;erow;');
    end;

    [Test]
    [HandlerFunctions('HQ1G0')]
    procedure AssistEdit_BothTriggers()
    begin
        Start('ASSIST');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q1G0")));
        Check('bopen;eopen;bag;eag;h;[;assist;bag;eag;];hend;row;erow;');
    end;

    [Test]
    [HandlerFunctions('HQ1G1')]
    procedure AssistEdit_BothTriggers_SourceTable()
    begin
        Start('ASSIST');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q1G1")));
        Check('bopen;eopen;bag;eag;h;[;assist;bag;eag;];hend;row;erow;');
    end;

    [Test]
    [HandlerFunctions('HQ1G0')]
    procedure Lookup_BothTriggers_NoRerun()
    begin
        Start('LOOKUP');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q1G0")));
        Check('bopen;eopen;bag;eag;h;[;lookup;];hend;row;erow;');
    end;

    [Test]
    [HandlerFunctions('HQ0G1')]
    procedure Lookup_ExtTriggerOnly_SourceTable_NoRerun()
    begin
        Start('LOOKUP');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q0G1")));
#if BC28PLUS
        Check('bopen;eopen;eag;h;[;lookup;];hend;row;erow;');
#else
        Check('bopen;eopen;h;[;lookup;];hend;row;erow;');
#endif
    end;

    [Test]
    [HandlerFunctions('HQ1G1')]
    procedure DrillDown_BothTriggers_SourceTable_NoRerun()
    begin
        Start('DRILL');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q1G1")));
        Check('bopen;eopen;bag;eag;h;[;drill;];hend;row;erow;');
    end;

    [Test]
    [HandlerFunctions('HQ1N1')]
    procedure DrillDown_ReportTrigger_NoExt_SourceTable_NoRerun()
    begin
        Start('DRILL');
        Observer.Observe('ok', Format(TryRunModal(Report::"RPC Q1N1")));
        Check('bopen;bag;h;[;drill;];hend;row;');
    end;

    [RequestPageHandler]
    procedure HQ0N0(var RP: TestRequestPage "RPC Q0N0")
    begin
        Log.Add('h');
        Log.Add('[');
        RP.F1.AssistEdit();
        Log.Add(']');
        RP.OK().Invoke();
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HQ0N1(var RP: TestRequestPage "RPC Q0N1")
    begin
        Log.Add('h');
        Log.Add('[');
        RP.F1.AssistEdit();
        Log.Add(']');
        RP.OK().Invoke();
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HQ0O0(var RP: TestRequestPage "RPC Q0O0")
    begin
        Log.Add('h');
        Log.Add('[');
        RP.F1.AssistEdit();
        Log.Add(']');
        RP.OK().Invoke();
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HQ0O1(var RP: TestRequestPage "RPC Q0O1")
    begin
        Log.Add('h');
        Log.Add('[');
        RP.F1.AssistEdit();
        Log.Add(']');
        RP.OK().Invoke();
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HQ0G0(var RP: TestRequestPage "RPC Q0G0")
    begin
        Log.Add('h');
        Log.Add('[');
        RP.F1.AssistEdit();
        Log.Add(']');
        RP.OK().Invoke();
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HQ0G1(var RP: TestRequestPage "RPC Q0G1")
    begin
        Log.Add('h');
        Log.Add('[');
        if Log.Mode() = 'LOOKUP' then
            RP.F1.Lookup()
        else
            RP.F1.AssistEdit();
        Log.Add(']');
        RP.OK().Invoke();
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HQ1A0(var RP: TestRequestPage "RPC Q1A0")
    begin
        Log.Add('h');
        Log.Add('[');
        RP.F1.AssistEdit();
        Log.Add(']');
        RP.OK().Invoke();
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HQ1B0(var RP: TestRequestPage "RPC Q1B0")
    begin
        Log.Add('h');
        Log.Add('[');
        RP.F1.AssistEdit();
        Log.Add(']');
        RP.OK().Invoke();
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HQ1N0(var RP: TestRequestPage "RPC Q1N0")
    begin
        Log.Add('h');
        Log.Add('[');
        RP.F1.AssistEdit();
        Log.Add(']');
        RP.OK().Invoke();
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HQ1N1(var RP: TestRequestPage "RPC Q1N1")
    begin
        Log.Add('h');
        Log.Add('[');
        if Log.Mode() = 'DRILL' then
            RP.F1.Drilldown()
        else
            RP.F1.AssistEdit();
        Log.Add(']');
        RP.OK().Invoke();
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HQ1O0(var RP: TestRequestPage "RPC Q1O0")
    begin
        Log.Add('h');
        Log.Add('[');
        RP.F1.AssistEdit();
        Log.Add(']');
        RP.OK().Invoke();
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HQ1O1(var RP: TestRequestPage "RPC Q1O1")
    begin
        Log.Add('h');
        Log.Add('[');
        RP.F1.AssistEdit();
        Log.Add(']');
        RP.OK().Invoke();
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HQ1G0(var RP: TestRequestPage "RPC Q1G0")
    begin
        Log.Add('h');
        Log.Add('[');
        if Log.Mode() = 'LOOKUP' then
            RP.F1.Lookup()
        else
            RP.F1.AssistEdit();
        Log.Add(']');
        RP.OK().Invoke();
        Log.Add('hend');
    end;

    [RequestPageHandler]
    procedure HQ1G1(var RP: TestRequestPage "RPC Q1G1")
    begin
        Log.Add('h');
        Log.Add('[');
        if Log.Mode() = 'DRILL' then
            RP.F1.Drilldown()
        else
            RP.F1.AssistEdit();
        Log.Add(']');
        RP.OK().Invoke();
        Log.Add('hend');
    end;
}
