// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: Assert; QclSubstFixtures.al
// Probe: al-runner issue 12341. Every expected value was measured on BC 28.5 (standalone app); the pull request run covers 27.5 and 29.0.
// Area: OnQueryClosePage of the request page when SubstituteReport replaces the report: Report.Run, Report.RunModal and
//   Report.RunRequestPage with the trigger answering No and Yes, and the same starts on a report variable, which the event does
//   not replace. A handler presses OK or leaves the page open.
// Each expected value is the log of the test (the event, the handler, the triggers, the report's triggers, "ran" after the call)
// followed by the last error.

codeunit 99868 "QCL Subst Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "QCL Subst State";
        Path: Text;
        Params: Text;

    local procedure Go(Form: Text; NewPath: Text; Answer: Boolean)
    var
        Subscriber: Codeunit "QCL Subst Subscriber";
        Rep: Report "QCL S Source";
    begin
        Path := NewPath;
        Params := '';
        State.Start(Answer);
        ClearLastError();
        BindSubscription(Subscriber);
        Commit();
        case Form of
            'run':
                Report.Run(Report::"QCL S Source");
            'modal':
                Report.RunModal(Report::"QCL S Source");
            'rrp':
                Params := Report.RunRequestPage(Report::"QCL S Source");
            'var':
                Rep.Run();
            'varmodal':
                Rep.RunModal();
            'varrrp':
                Params := Rep.RunRequestPage();
        end;
        State.Add('ran');
        UnbindSubscription(Subscriber);
    end;

    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(Expected, State.Log() + 'err=' + GetLastErrorCode() + '/' + GetLastErrorText(), 'log and last error');
    end;

    local procedure Clean(Expected: Text)
    begin
        Check(Expected + 'err=/');
    end;

    local procedure Vetoed(Expected: Text)
    begin
        Check(Expected + 'err=FormCloseNotAllowed/The page cannot be closed at this time.');
    end;

    local procedure CheckParams(Expected: Text)
    begin
        Assert.AreEqual(Expected, Params, 'returned parameters');
    end;

    local procedure NoOptions(ReportName: Text; ReportId: Text): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters name="' + ReportName + '" id="' + ReportId + '"><DataItems><DataItem name="Num">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>');
    end;

    local procedure CheckPart(Part: Text)
    begin
        Assert.IsTrue(StrPos(Params, Part) > 0, 'returned parameters hold ' + Part + ': ' + Params);
    end;

    [RequestPageHandler]
    procedure HTarget(var RP: TestRequestPage "QCL S Target")
    begin
        Handle();
        if Path = 'ok' then begin
            RP.ChoiceCtl.SetValue('a');
            RP.OK().Invoke();
        end;
        State.Add('hEnd');
    end;

    [RequestPageHandler]
    procedure HSource(var RP: TestRequestPage "QCL S Source")
    begin
        Handle();
        State.Add('hEnd');
    end;

    local procedure Handle()
    begin
        State.Add('h');
    end;

    [Test]
    [HandlerFunctions('HTarget')]
    procedure Run_OK_No()
    begin
        Go('run', 'ok', false);
        Vetoed('Sub(Normal);T Init;h;T Q OK a;hEnd;T Q Cancel a;T Pre=a;T1;T2;T Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HTarget')]
    procedure Run_OK_Yes()
    begin
        Go('run', 'ok', true);
        Clean('Sub(Normal);T Init;h;T Q OK a;T C;hEnd;T Pre=a;T1;T2;T Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HTarget')]
    procedure Run_Leave_No()
    begin
        Go('run', 'leave', false);
        Vetoed('Sub(Normal);T Init;h;hEnd;T Q Cancel ;T Pre=;T1;T2;T Post=;ran;');
    end;

    [Test]
    [HandlerFunctions('HTarget')]
    procedure Run_Leave_Yes()
    begin
        Go('run', 'leave', true);
        Clean('Sub(Normal);T Init;h;hEnd;T Q Cancel ;T C;ran;');
    end;

    [Test]
    [HandlerFunctions('HTarget')]
    procedure Modal_OK_No()
    begin
        Go('modal', 'ok', false);
        Vetoed('Sub(RunModal);T Init;h;T Q OK a;hEnd;T Q Cancel a;T Pre=a;T1;T2;T Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HTarget')]
    procedure Modal_OK_Yes()
    begin
        Go('modal', 'ok', true);
        Clean('Sub(RunModal);T Init;h;T Q OK a;T C;hEnd;T Pre=a;T1;T2;T Post=a;ran;');
    end;

    [Test]
    [HandlerFunctions('HTarget')]
    procedure Modal_Leave_No()
    begin
        Go('modal', 'leave', false);
        Vetoed('Sub(RunModal);T Init;h;hEnd;T Q Cancel ;T Pre=;T1;T2;T Post=;ran;');
    end;

    [Test]
    [HandlerFunctions('HTarget')]
    procedure Modal_Leave_Yes()
    begin
        Go('modal', 'leave', true);
        Clean('Sub(RunModal);T Init;h;hEnd;T Q Cancel ;T C;ran;');
    end;

    [Test]
    [HandlerFunctions('HTarget')]
    procedure Params_OK_No()
    begin
        Go('rrp', 'ok', false);
        Vetoed('Sub(ParametersOnly);T Init;h;T Q OK a;hEnd;T Q Cancel a;T Pre=a;T1;T2;T Post=a;ran;');
        CheckParams(NoOptions('QCL S Target', '99869'));
    end;

    [Test]
    [HandlerFunctions('HTarget')]
    procedure Params_OK_Yes()
    begin
        Go('rrp', 'ok', true);
        Clean('Sub(ParametersOnly);T Init;h;T Q OK a;T C;hEnd;ran;');
        CheckPart('<ReportParameters name="QCL S Target" id="99869">');
        CheckPart('<Options><Field name="Choice">a</Field></Options>');
        CheckPart('<DataItem name="Num">VERSION(1) SORTING(Field1)</DataItem>');
    end;

    [Test]
    [HandlerFunctions('HTarget')]
    procedure Params_Leave_No()
    begin
        Go('rrp', 'leave', false);
        Vetoed('Sub(ParametersOnly);T Init;h;hEnd;T Q Cancel ;T Pre=;T1;T2;T Post=;ran;');
        CheckParams(NoOptions('QCL S Target', '99869'));
    end;

    [Test]
    [HandlerFunctions('HTarget')]
    procedure Params_Leave_Yes()
    begin
        Go('rrp', 'leave', true);
        Clean('Sub(ParametersOnly);T Init;h;hEnd;T Q Cancel ;T C;ran;');
        CheckParams('');
    end;

    // A report variable: the event is not raised and the report of the variable runs.

    [Test]
    [HandlerFunctions('HSource')]
    procedure VariableRun_Leave_No()
    begin
        Go('var', 'leave', false);
        Vetoed('S Init;h;hEnd;S Q Cancel ;S Pre=;S1;S2;S Post=;ran;');
    end;

    [Test]
    [HandlerFunctions('HSource')]
    procedure VariableModal_Leave_No()
    begin
        Go('varmodal', 'leave', false);
        Vetoed('S Init;h;hEnd;S Q Cancel ;S Pre=;S1;S2;S Post=;ran;');
    end;

    [Test]
    [HandlerFunctions('HSource')]
    procedure VariableParams_Leave_No()
    begin
        Go('varrrp', 'leave', false);
        Vetoed('S Init;h;hEnd;S Q Cancel ;S Pre=;S1;S2;S Post=;ran;');
        CheckParams(NoOptions('QCL S Source', '99868'));
    end;
}
