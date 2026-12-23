// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects of RifObjects.al
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 27.5, 28.5 and 29.0.
// Facts:
//   - with TestPermissions = Disabled, a processing-only report with InherentPermissions = X, InherentEntitlements = X or both
//     runs the same triggers, with the same permissions, filters and writes as its twin without them, for Run, RunModal, a
//     record argument, a report variable (with and without SetTableView), Execute, a substituted report in both directions
//     and a start from an event subscriber;
//   - the same holds for SaveAs Xml of a report with a dataset (static and variable) and for Report.RunRequestPage.
// BC versions: 27 - 29

codeunit 61944 "LT RIF Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Trace: Codeunit "LT RIF Trace";

    local procedure Seed()
    var
        Row: Record "LT RIF Row";
        Side: Record "LT RIF Side";
        i: Integer;
    begin
        Row.DeleteAll();
        Side.DeleteAll();
        for i := 1 to 2 do begin
            Row.Id := i;
            Row.Insert();
        end;
        Commit();
        Trace.Take();
    end;

    local procedure Check(Form: Text)
    var
        N: Text;
    begin
        N := Outcome(Form, Report::"LT RIF PN");
        Observer.Observe('N ran', Format(StrPos(N, 'row 2;') > 0));
        Observer.Observe('X', Format(Outcome(Form, Report::"LT RIF PX") = N));
        Observer.Observe('E', Format(Outcome(Form, Report::"LT RIF PE") = N));
        Observer.Observe('B', Format(Outcome(Form, Report::"LT RIF PB") = N));
        Observer.Expect('N ran', 'Yes');
        Observer.Expect('X', 'Yes');
        Observer.Expect('E', 'Yes');
        Observer.Expect('B', 'Yes');
        Observer.Verify();
    end;

    local procedure Outcome(Form: Text; ReportId: Integer): Text
    var
        Row: Record "LT RIF Row";
        Swap: Codeunit "LT RIF Swap";
        Publisher: Codeunit "LT RIF Publisher";
        Reference: RecordRef;
    begin
        Seed();
        case Form of
            'RUN':
                Report.Run(ReportId, false);
            'MODAL':
                Report.RunModal(ReportId, false);
            'RECORD':
                begin
                    Row.SetRange(Id, 2);
                    Report.Run(ReportId, false, false, Row);
                end;
            'EXECUTE':
                begin
                    Row.SetRange(Id, 2);
                    Reference.GetTable(Row);
                    Report.Execute(ReportId, '', Reference);
                end;
            'SWAPTO':
                begin
                    BindSubscription(Swap);
                    Trace.Swap(Report::"LT RIF PT", ReportId);
                    Report.Run(Report::"LT RIF PT", false);
                    UnbindSubscription(Swap);
                    Trace.Swap(0, 0);
                end;
            'SWAPAWAY':
                begin
                    BindSubscription(Swap);
                    Trace.Swap(ReportId, Report::"LT RIF PN");
                    Report.Run(ReportId, false);
                    UnbindSubscription(Swap);
                    Trace.Swap(0, 0);
                end;
            'SUBSCRIBER':
                Publisher.OnStart(ReportId);
        end;
        exit(Trace.Take());
    end;

    local procedure CheckVariable(Form: Text)
    var
        N: Text;
    begin
        N := VariableOutcome(Form, 'N');
        Observer.Observe('N ran', Format(StrPos(N, 'row 2;') > 0));
        Observer.Observe('X', Format(VariableOutcome(Form, 'X') = N));
        Observer.Observe('E', Format(VariableOutcome(Form, 'E') = N));
        Observer.Observe('B', Format(VariableOutcome(Form, 'B') = N));
        Observer.Expect('N ran', 'Yes');
        Observer.Expect('X', 'Yes');
        Observer.Expect('E', 'Yes');
        Observer.Expect('B', 'Yes');
        Observer.Verify();
    end;

    local procedure VariableOutcome(Form: Text; Letter: Text): Text
    var
        Row: Record "LT RIF Row";
        ReportN: Report "LT RIF PN";
        ReportX: Report "LT RIF PX";
        ReportE: Report "LT RIF PE";
        ReportB: Report "LT RIF PB";
    begin
        Seed();
        Row.SetRange(Id, 2);
        case Letter of
            'N':
                begin
                    ReportN.UseRequestPage(false);
                    if Form = 'VIEW' then
                        ReportN.SetTableView(Row);
                    if Form = 'MODAL' then
                        ReportN.RunModal()
                    else
                        ReportN.Run();
                end;
            'X':
                begin
                    ReportX.UseRequestPage(false);
                    if Form = 'VIEW' then
                        ReportX.SetTableView(Row);
                    if Form = 'MODAL' then
                        ReportX.RunModal()
                    else
                        ReportX.Run();
                end;
            'E':
                begin
                    ReportE.UseRequestPage(false);
                    if Form = 'VIEW' then
                        ReportE.SetTableView(Row);
                    if Form = 'MODAL' then
                        ReportE.RunModal()
                    else
                        ReportE.Run();
                end;
            'B':
                begin
                    ReportB.UseRequestPage(false);
                    if Form = 'VIEW' then
                        ReportB.SetTableView(Row);
                    if Form = 'MODAL' then
                        ReportB.RunModal()
                    else
                        ReportB.Run();
                end;
        end;
        exit(Trace.Take());
    end;

    [Test]
    procedure RIF_Run_ProcessingOnly()
    begin
        Check('RUN');
    end;

    [Test]
    procedure RIF_RunModal_ProcessingOnly()
    begin
        Check('MODAL');
    end;

    [Test]
    procedure RIF_Run_RecordArgument()
    begin
        Check('RECORD');
    end;

    [Test]
    procedure RIF_Execute_RecordRef()
    begin
        Check('EXECUTE');
    end;

    [Test]
    procedure RIF_Run_SubstitutedToTheReport()
    begin
        Check('SWAPTO');
    end;

    [Test]
    procedure RIF_Run_SubstitutedAway()
    begin
        Check('SWAPAWAY');
    end;

    [Test]
    procedure RIF_Run_FromEventSubscriber()
    begin
        Check('SUBSCRIBER');
    end;

    [Test]
    procedure RIF_Variable_Run()
    begin
        CheckVariable('RUN');
    end;

    [Test]
    procedure RIF_Variable_RunModal()
    begin
        CheckVariable('MODAL');
    end;

    [Test]
    procedure RIF_Variable_SetTableView_Run()
    begin
        CheckVariable('VIEW');
    end;

    [Test]
    procedure RIF_SaveAs_Xml()
    begin
        CheckSave('STATIC');
    end;

    [Test]
    procedure RIF_Variable_SaveAs_Xml()
    begin
        CheckSave('VARIABLE');
    end;

    [Test]
    [HandlerFunctions('RequestPageN,RequestPageX,RequestPageE,RequestPageB')]
    procedure RIF_RunRequestPage()
    var
        N: Text;
    begin
        N := RequestPageOutcome(Report::"LT RIF PN");
        Observer.Observe('N handler', Format((StrPos(N, 'handler;') > 0) and (StrPos(N, 'parameters=Yes') > 0)));
        Observer.Observe('X', Format(RequestPageOutcome(Report::"LT RIF PX") = N));
        Observer.Observe('E', Format(RequestPageOutcome(Report::"LT RIF PE") = N));
        Observer.Observe('B', Format(RequestPageOutcome(Report::"LT RIF PB") = N));
        Observer.Expect('N handler', 'Yes');
        Observer.Expect('X', 'Yes');
        Observer.Expect('E', 'Yes');
        Observer.Expect('B', 'Yes');
        Observer.Verify();
    end;

    local procedure RequestPageOutcome(ReportId: Integer): Text
    var
        Parameters: Text;
    begin
        Seed();
        Parameters := Report.RunRequestPage(ReportId);
        exit(Trace.Take() + 'parameters=' + Format(Parameters <> ''));
    end;

    local procedure CheckSave(Form: Text)
    var
        N: Text;
    begin
        N := SaveOutcome(Form, 'N');
        Observer.Observe('N saved', Format((StrPos(N, 'ok=Yes items=2 ') = 1) and (StrPos(N, 'row 2;') > 0)));
        Observer.Observe('X', Format(SaveOutcome(Form, 'X') = N));
        Observer.Observe('E', Format(SaveOutcome(Form, 'E') = N));
        Observer.Observe('B', Format(SaveOutcome(Form, 'B') = N));
        Observer.Expect('N saved', 'Yes');
        Observer.Expect('X', 'Yes');
        Observer.Expect('E', 'Yes');
        Observer.Expect('B', 'Yes');
        Observer.Verify();
    end;

    local procedure SaveOutcome(Form: Text; Letter: Text): Text
    var
        SavedN: Report "LT RIF SN";
        SavedX: Report "LT RIF SX";
        SavedE: Report "LT RIF SE";
        SavedB: Report "LT RIF SB";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Items: Integer;
        Ok: Boolean;
    begin
        Seed();
        TempBlob.CreateOutStream(OutS);
        case Form + Letter of
            'STATICN':
                Ok := Report.SaveAs(Report::"LT RIF SN", '', ReportFormat::Xml, OutS);
            'STATICX':
                Ok := Report.SaveAs(Report::"LT RIF SX", '', ReportFormat::Xml, OutS);
            'STATICE':
                Ok := Report.SaveAs(Report::"LT RIF SE", '', ReportFormat::Xml, OutS);
            'STATICB':
                Ok := Report.SaveAs(Report::"LT RIF SB", '', ReportFormat::Xml, OutS);
            'VARIABLEN':
                Ok := SavedN.SaveAs('', ReportFormat::Xml, OutS);
            'VARIABLEX':
                Ok := SavedX.SaveAs('', ReportFormat::Xml, OutS);
            'VARIABLEE':
                Ok := SavedE.SaveAs('', ReportFormat::Xml, OutS);
            'VARIABLEB':
                Ok := SavedB.SaveAs('', ReportFormat::Xml, OutS);
        end;
        TempBlob.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            while StrPos(Line, '<DataItem ') > 0 do begin
                Items += 1;
                Line := CopyStr(Line, StrPos(Line, '<DataItem ') + 10);
            end;
        end;
        exit('ok=' + Format(Ok) + ' items=' + Format(Items) + ' ' + Trace.Take());
    end;

    [RequestPageHandler]
    procedure RequestPageN(var RequestPage: TestRequestPage "LT RIF PN")
    begin
        Trace.Add('handler');
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure RequestPageX(var RequestPage: TestRequestPage "LT RIF PX")
    begin
        Trace.Add('handler');
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure RequestPageE(var RequestPage: TestRequestPage "LT RIF PE")
    begin
        Trace.Add('handler');
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure RequestPageB(var RequestPage: TestRequestPage "LT RIF PB")
    begin
        Trace.Add('handler');
        RequestPage.OK().Invoke();
    end;
}
