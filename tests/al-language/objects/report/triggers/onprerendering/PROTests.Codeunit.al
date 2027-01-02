// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-triggers
// Scope: in-scope
// Fixtures used: PROFixtures.al, "Probe Observer"
// Facts: the order of OnPreRendering between a report and two or three reportextensions of one app.
// Every expected value was observed on a local BC 28.5 service tier with a standalone app.
codeunit 69608 "PRO Order Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "PRO Log";

    [Test]
    procedure Three()
    begin
        ClearLastError();
        Save('xml', 69634, ReportFormat::Xml, false, -1, '');
        Observer.Expect('xml', 'done data=true text= code= log=pre;base[];e69640["base"];e69641["base","e69640"];e69642["base","e69640","e69641"];post;');
        Observer.Verify();
    end;

    [Test]
    procedure Two()
    begin
        ClearLastError();
        Save('xml', 69635, ReportFormat::Xml, false, -1, '');
        Observer.Expect('xml', 'done data=true text= code= log=pre;base[];e69643["base"];e69644["base","e69643"];post;');
        Observer.Verify();
    end;

    local procedure Save(Name: Text; ReportId: Integer; Fmt: ReportFormat; Used: Boolean; Writer: Integer; Json: Text)
    var
        Answer: Text;
    begin
        Log.Init();
        Log.SetPayload(Writer, Json);
        Answer := Invoke(ReportId, Fmt, Used);
        Observer.Observe(Name, Answer + ' log=' + Log.Take());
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
}
