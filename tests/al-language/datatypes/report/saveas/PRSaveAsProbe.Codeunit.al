// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Probe: written against a real BC 27.5 service tier; every literal below is what that tier produced. Other BC versions were not measured.
//
// Report.SaveAs of a report with DefaultLayout = RDLC but no layout file: Xml answers true and writes; Pdf, Html, Word and Excel answer false, write nothing and set
// "Report <id> does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom." in GetLastErrorText.
// Fixtures used: PR Oid Row (69543), self-contained report 69547, codeunit 69549
// BC versions: 27.5

report 69547 "PR Save Report"
{
    ProcessingOnly = false;
    DefaultLayout = RDLC;

    dataset
    {
        dataitem(Row; "PR Oid Row")
        {
            column(IdCol; Id) { }
        }
    }
}

codeunit 69549 "PR Save As Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "PR Oid Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
    end;

    local procedure Size(var TempBlob: Codeunit "Temp Blob"): Text
    begin
        exit(Format(TempBlob.Length() > 0));
    end;

    [Test]
    procedure SaveAs_Formats_OfReportWithoutLayoutFile()
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Ok: Boolean;
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        TempBlob.CreateOutStream(OutS);
        Ok := Report.SaveAs(Report::"PR Save Report", '', ReportFormat::Xml, OutS);
        Observer.Observe('xml', Format(Ok) + ' written=' + Size(TempBlob));
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Report.SaveAs(Report::"PR Save Report", '', ReportFormat::Pdf, OutS);
        Observer.Observe('pdf', Format(Ok) + ' written=' + Size(TempBlob));
        Observer.Observe('pdf_error', GetLastErrorText());
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Report.SaveAs(Report::"PR Save Report", '', ReportFormat::Html, OutS);
        Observer.Observe('html', Format(Ok) + ' written=' + Size(TempBlob));
        Observer.Observe('html_error', GetLastErrorText());
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Report.SaveAs(Report::"PR Save Report", '', ReportFormat::Word, OutS);
        Observer.Observe('word', Format(Ok) + ' written=' + Size(TempBlob));
        Observer.Observe('word_error', GetLastErrorText());
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Report.SaveAs(Report::"PR Save Report", '', ReportFormat::Excel, OutS);
        Observer.Observe('excel', Format(Ok) + ' written=' + Size(TempBlob));
        Observer.Observe('excel_error', GetLastErrorText());
        Observer.Expect('xml', 'Yes written=Yes');
        Observer.Expect('pdf', 'No written=No');
        Observer.Expect('pdf_error', 'Report 69547 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('html', 'No written=No');
        Observer.Expect('html_error', 'Report 69547 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('word', 'No written=No');
        Observer.Expect('word_error', 'Report 69547 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('excel', 'No written=No');
        Observer.Expect('excel_error', 'Report 69547 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Verify();
    end;

    local procedure OneLine(Declaration: Text): Text
    begin
        exit(Declaration + '<ReportParameters><Options>' + SetStartTxt + '</Options></ReportParameters>');
    end;

    local procedure Utf16(): Text
    begin
        exit(OneLine('<?xml version="1.0" encoding="utf-16" standalone="yes"?>'));
    end;

    local procedure Utf8(): Text
    begin
        exit(OneLine('<?xml version="1.0" encoding="utf-8" standalone="yes"?>'));
    end;

    local procedure NoStandalone(): Text
    begin
        exit(OneLine('<?xml version="1.0"?>'));
    end;

    local procedure Indented(): Text
    var
        CrLf: Text[2];
    begin
        CrLf[1] := 13;
        CrLf[2] := 10;
        exit('<?xml version="1.0" standalone="yes"?>' + CrLf + '<ReportParameters>' + CrLf + '  <Options>' + CrLf + '    ' + SetStartTxt + CrLf +
            '  </Options>' + CrLf + '</ReportParameters>');
    end;

    local procedure WrittenFrom(Template: Text): Text
    var
        Doc: XmlDocument;
        Node: XmlNode;
        Xml: Text;
    begin
        XmlDocument.ReadFrom(Template, Doc);
        Doc.SelectSingleNode('ReportParameters/Options/Field[@name="StartDate"]', Node);
        Node.AsXmlElement().Add(XmlText.Create('2026-01-15'));
        Doc.WriteTo(Xml);
        exit(Xml);
    end;

    [TryFunction]
    local procedure TrySaveAs(Parameters: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Report.SaveAs(Report::"LT RPStr Rpt", Parameters, ReportFormat::Xml, OutS);
    end;

    [TryFunction]
    local procedure TryExecute(Parameters: Text)
    begin
        Report.Execute(Report::"LT RPStr Exec Rpt", Parameters);
    end;

    [TryFunction]
    local procedure TryRunRequestPage(Parameters: Text; var Returned: Text)
    begin
        Returned := Report.RunRequestPage(Report::"LT RPStr Rpt", Parameters);
    end;

    local procedure RunCase(var Observer: Codeunit "Probe Observer"; Name: Text; Parameters: Text; Mode: Text)
    var
        Ok: Boolean;
        Returned: Text;
    begin
        Log.Take();
        ClearLastError();
        case Mode of
            'saveas':
                Ok := TrySaveAs(Parameters);
            'execute':
                Ok := TryExecute(Parameters);
            'runrequestpage':
                Ok := TryRunRequestPage(Parameters, Returned);
        end;
        Observer.Observe(Name + ' ok', Format(Ok));
        if not Ok then begin
            Observer.Observe(Name + ' error', GetLastErrorText());
            Observer.Observe(Name + ' code', GetLastErrorCode());
            ClearLastError();
        end;
        Observer.Observe(Name + ' log', Log.Take());
        if Mode = 'runrequestpage' then
            Observer.Observe(Name + ' returned', Returned);
    end;

    local procedure RunOneLine(var Observer: Codeunit "Probe Observer"; Mode: Text)
    begin
        RunCase(Observer, 'utf-16 one line', Utf16(), Mode);
        RunCase(Observer, 'utf-8 one line', Utf8(), Mode);
        RunCase(Observer, 'no standalone', NoStandalone(), Mode);
    end;

    local procedure RunIndented(var Observer: Codeunit "Probe Observer"; Mode: Text)
    begin
        RunCase(Observer, 'indented by hand', Indented(), Mode);
        RunCase(Observer, 'WriteTo bare root', WrittenFrom(TemplateTxt), Mode);
        RunCase(Observer, 'WriteTo named root', WrittenFrom(NamedTemplateTxt), Mode);
    end;

    local procedure RunAll(var Observer: Codeunit "Probe Observer"; Mode: Text)
    begin
        RunOneLine(Observer, Mode);
        RunIndented(Observer, Mode);
    end;

    [Test]
    procedure RPS_SaveAs_DeclarationShapes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 'saveas');
        Observer.Expect('utf-16 one line ok', 'Yes');
        Observer.Expect('utf-16 one line log', 'pre start=[2026-01-15] note=[init];rows=1;');
        Observer.Expect('utf-8 one line ok', 'Yes');
        Observer.Expect('utf-8 one line log', 'pre start=[2026-01-15] note=[init];rows=1;');
        Observer.Expect('no standalone ok', 'Yes');
        Observer.Expect('no standalone log', 'pre start=[2026-01-15] note=[init];rows=1;');
        Observer.Expect('indented by hand ok', 'Yes');
        Observer.Expect('indented by hand log', 'pre start=[2026-01-15] note=[init];rows=1;');
        Observer.Expect('WriteTo bare root ok', 'Yes');
        Observer.Expect('WriteTo bare root log', 'pre start=[2026-01-15] note=[];rows=1;');
        Observer.Expect('WriteTo named root ok', 'Yes');
        Observer.Expect('WriteTo named root log', 'pre start=[2026-01-15] note=[];rows=1;');
        Observer.Verify();
    end;

    var
        Log: Codeunit "LT RPStr Log";
        SetStartTxt: Label '<Field name="StartDate">2026-01-15</Field>', Locked = true;
        TemplateTxt: Label '<?xml version="1.0" standalone="yes"?><ReportParameters><Options><Field name="StartDate" /><Field name="NoteText" /></Options></ReportParameters>', Locked = true;
        NamedTemplateTxt: Label '<?xml version="1.0" standalone="yes"?><ReportParameters name="LT RPStr Rpt" id="76400"><Options><Field name="StartDate" /><Field name="NoteText" /></Options></ReportParameters>', Locked = true;
}
