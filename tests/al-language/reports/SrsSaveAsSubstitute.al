// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained reports 99230-99236, codeunits 99237-99239
// Probe: observe probe (al-runner issue 10221, 2026-12-03); standalone app first on local BC 27.5, 28.5 and 29.0; every literal asserted below is what the BC service tier produced.
// Facts: which static report calls raise SubstituteReport (Reporting Triggers) and ReportManagement's OnAfterSubstituteReport, with which RunMode,
//   and which report runs after a subscriber sets NewReportId: Report.SaveAs by number as Xml (with and without parameters), Pdf, Word, Excel and
//   Html, of reports with no layout, an RDLC, a Word and an Excel layout and processing-only reports; the variable SaveAs; Report.Print of a
//   processing-only report with UseSystemPrinter; Report.Execute of a report with no layout. OnDocumentReady after an Xml dataset.
//   Related pins: reports/Y14ReportSubstitute.al, events/platform-triggers/PeVTests.al, events/platform-triggers/ReportEventsMoreCallForms.al.
// BC versions: 27, 28, 29

report 99230 "LT SRS NoLayout A"
{
    UsageCategory = None;
    dataset
    {
        dataitem(Line; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Val; 'VALA') { }
        }
    }
    trigger OnInitReport()
    begin
        Log.Add('A-init');
    end;
    var
        Log: Codeunit "LT SRS Log";
}

report 99231 "LT SRS NoLayout B"
{
    UsageCategory = None;
    dataset
    {
        dataitem(Line; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Val; 'VALB') { }
        }
    }
    trigger OnInitReport()
    begin
        Log.Add('B-init');
    end;
    var
        Log: Codeunit "LT SRS Log";
}

report 99235 "LT SRS ProcOnly Prn A"
{
    ProcessingOnly = true;
    UseSystemPrinter = true;
    UseRequestPage = false;
    trigger OnPreReport()
    begin
        Log.Add('PA-pre');
    end;
    var
        Log: Codeunit "LT SRS Log";
}

report 99236 "LT SRS ProcOnly Prn B"
{
    ProcessingOnly = true;
    UseSystemPrinter = true;
    UseRequestPage = false;
    trigger OnPreReport()
    begin
        Log.Add('PB-pre');
    end;
    var
        Log: Codeunit "LT SRS Log";
}

report 99232 "LT SRS Rdlc C"
{
    DefaultRenderingLayout = LtSrsRdlc;
    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(AmNum; Number) { }
            column(AmReq; ReqText) { }
            column(AmMark; 'AMMARK') { }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }
    rendering
    {
        layout(LtSrsRdlc)
        {
            Type = RDLC;
            LayoutFile = './reports/LtSrsRdlc.rdlc';
        }
    }
    var
        ReqText: Text[50];
}

report 99233 "LT SRS Word W"
{
    DefaultRenderingLayout = LtSrsWord;
    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(AmNum; Number) { }
            column(AmReq; ReqText) { }
            column(AmMark; 'AMMARK') { }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }
    rendering
    {
        layout(LtSrsWord)
        {
            Type = Word;
            LayoutFile = './reports/LtSrsWord.docx';
        }
    }
    var
        ReqText: Text[50];
}

report 99234 "LT SRS Excel X"
{
    DefaultRenderingLayout = LtSrsExcel;
    dataset
    {
        dataitem(AmRow; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = filter(1 .. 3));
            column(AmNum; Number) { }
            column(AmReq; ReqText) { }
            column(AmMark; 'AMMARK') { }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ReqText; ReqText) { ApplicationArea = All; Caption = 'Request text'; }
            }
        }
    }
    rendering
    {
        layout(LtSrsExcel)
        {
            Type = Excel;
            LayoutFile = './reports/LtSrsExcel.xlsx';
        }
    }
    var
        ReqText: Text[50];
}


codeunit 99238 "LT SRS Log"
{
    SingleInstance = true;
    var
        Text: Text;
    procedure Add(Entry: Text)
    begin
        Text += Entry + ';';
    end;
    procedure Take(): Text
    var
        Observer: Codeunit "Probe Observer";
    begin
        R := Text;
        Text := '';
        exit(R);
    end;
}

codeunit 99237 "LT SRS Subs"
{
    EventSubscriberInstance = Manual;
    var
        Log: Codeunit "LT SRS Log";
        FromId: Integer;
        ToId: Integer;
        UseAfter: Boolean;

    procedure Bind(NewFrom: Integer; NewTo: Integer; NewUseAfter: Boolean)
    begin
        FromId := NewFrom;
        ToId := NewTo;
        UseAfter := NewUseAfter;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'SubstituteReport', '', false, false)]
    local procedure OnSubstitute(ReportId: Integer; RunMode: Option Normal,ParametersOnly,Execute,Print,SaveAs,RunModal; RequestPageXml: Text; RecordRef: RecordRef; var NewReportId: Integer)
    begin
        Log.Add('Sub(' + Format(ReportId) + ',' + Format(RunMode) + ',in=' + Format(NewReportId) + ')');
        if (not UseAfter) and (ReportId = FromId) then
            NewReportId := ToId;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterSubstituteReport', '', false, false)]
    local procedure OnAfterSubstitute(ReportId: Integer; RunMode: Option; RequestPageXml: Text; RecordRef: RecordRef; var NewReportId: Integer)
    begin
        Log.Add('After(' + Format(ReportId) + ',in=' + Format(NewReportId) + ')');
        if UseAfter and (ReportId = FromId) then
            NewReportId := ToId;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentReady', '', false, false)]
    local procedure OnReady(ObjectId: Integer; ObjectPayload: JsonObject; DocumentStream: InStream; var TargetStream: OutStream; var Success: Boolean)
    begin
        Log.Add('Ready(' + Format(ObjectId) + ')');
    end;
}

codeunit 99239 "LT SRS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT SRS Log";

    [TryFunction]
    local procedure TryCall(Which: Text; Id: Integer; var Output: Text)
    var
        RepA: Report "LT SRS NoLayout A";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        Saved: Boolean;
    begin
        Output := '';
        TempBlob.CreateOutStream(OutStr);
        Saved := true;
        case Which of
            'xml':
                Saved := Report.SaveAs(Id, '', ReportFormat::Xml, OutStr);
            'xml var':
                Saved := RepA.SaveAs('', ReportFormat::Xml, OutStr);
            'xml params':
                Saved := Report.SaveAs(Id, '<?xml version="1.0" standalone="yes"?><ReportParameters></ReportParameters>', ReportFormat::Xml, OutStr);
            'pdf':
                Saved := Report.SaveAs(Id, '', ReportFormat::Pdf, OutStr);
            'word':
                Saved := Report.SaveAs(Id, '', ReportFormat::Word, OutStr);
            'excel':
                Saved := Report.SaveAs(Id, '', ReportFormat::Excel, OutStr);
            'html':
                Saved := Report.SaveAs(Id, '', ReportFormat::Html, OutStr);
            'print':
                Report.Print(Id, '');
            'execute':
                Report.Execute(Id, '');
        end;
        TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
        InStr.Read(Output);
        if Which in ['xml', 'xml var'] then
            Output := 'saved=' + Format(Saved) + '|' + Head(Output)
        else
            Output := 'saved=' + Format(Saved) + '|len>0=' + Format(TempBlob.Length() > 0);
    end;

    local procedure Head(Xml: Text): Text
    var
        P: Integer;
        Observer: Codeunit "Probe Observer";
    begin
        P := StrPos(Xml, '<ReportDataSet name=');
        if P > 0 then
            R := CopyStr(Xml, P + 15, 40)
        else
            R := 'nohead:' + CopyStr(Xml, 1, 40);
        if StrPos(Xml, 'VALA') > 0 then
            R += '|VALA';
        if StrPos(Xml, 'VALB') > 0 then
            R += '|VALB';
        if StrPos(Xml, 'AMMARK') > 0 then
            R += '|AMMARK';
        exit(R);
    end;

    local procedure Cell(Observer: Codeunit "Probe Observer"; Name: Text; Which: Text; Id: Integer; FromId: Integer; ToId: Integer; UseAfter: Boolean)
    var
        Subs: Codeunit "LT SRS Subs";
        Output: Text;
        Ok: Boolean;
    begin
        ClearLastError();
        Log.Take();
        Commit();
        Subs.Bind(FromId, ToId, UseAfter);
        BindSubscription(Subs);
        Ok := TryCall(Which, Id, Output);
        UnbindSubscription(Subs);
        Observer.Observe(Name + ' ok', Format(Ok));
        Observer.ObserveError(Name);
        Observer.Observe(Name + ' log', Log.Take());
        Observer.Observe(Name + ' out', Output);
    end;


    [Test]
    procedure Xml_NoLayout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'A nosub', 'xml', 99230, 0, 0, false);
        Cell(Observer, 'A to B sub', 'xml', 99230, 99230, 99231, false);
        Cell(Observer, 'A to B after', 'xml', 99230, 99230, 99231, true);
        Observer.Finish();
    end;

    [Test]
    procedure Xml_AcrossLayouts()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'A to C', 'xml', 99230, 99230, 99232, false);
        Cell(Observer, 'C to A', 'xml', 99232, 99232, 99230, false);
        Cell(Observer, 'W to A', 'xml', 99233, 99233, 99230, false);
        Cell(Observer, 'W to C', 'xml', 99233, 99233, 99232, false);
        Cell(Observer, 'X to A', 'xml', 99234, 99234, 99230, false);
        Cell(Observer, 'X nosub', 'xml', 99234, 0, 0, false);
        Cell(Observer, 'A to procOnly', 'xml', 99230, 99230, 99235, false);
        Observer.Finish();
    end;

    [Test]
    procedure Xml_Variable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'var A to B', 'xml var', 99230, 99230, 99231, false);
        Observer.Finish();
    end;

    [Test]
    procedure Render_NoLayout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'pdf A nosub', 'pdf', 99230, 0, 0, false);
        Cell(Observer, 'pdf A to B', 'pdf', 99230, 99230, 99231, false);
        Cell(Observer, 'pdf A to W', 'pdf', 99230, 99230, 99233, false);
        Cell(Observer, 'word A to B', 'word', 99230, 99230, 99231, false);
        Cell(Observer, 'excel A to B', 'excel', 99230, 99230, 99231, false);
        Cell(Observer, 'html A to B', 'html', 99230, 99230, 99231, false);
        Observer.Finish();
    end;

    [Test]
    procedure Render_WordSource()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'pdf W to A', 'pdf', 99233, 99233, 99230, false);
        Cell(Observer, 'word W to X', 'word', 99233, 99233, 99234, false);
        Cell(Observer, 'excel X to W', 'excel', 99234, 99234, 99233, false);
        Observer.Finish();
    end;

    [Test]
    procedure Print_ProcOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'print PA nosub', 'print', 99235, 0, 0, false);
        Cell(Observer, 'print PA to PB', 'print', 99235, 99235, 99236, false);
        Observer.Finish();
    end;

    [Test]
    procedure Execute_NoLayout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'execute A to B', 'execute', 99230, 99230, 99231, false);
        Observer.Finish();
    end;


    [Test]
    procedure Matrix_A()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'xml A', 'xml', 99230, 0, 0, false);
        Cell(Observer, 'xml params A', 'xml params', 99230, 0, 0, false);
        Cell(Observer, 'pdf A', 'pdf', 99230, 0, 0, false);
        Cell(Observer, 'word A', 'word', 99230, 0, 0, false);
        Cell(Observer, 'excel A', 'excel', 99230, 0, 0, false);
        Cell(Observer, 'html A', 'html', 99230, 0, 0, false);
        Observer.Finish();
    end;

    [Test]
    procedure Matrix_C()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'xml C', 'xml', 99232, 0, 0, false);
        Cell(Observer, 'xml params C', 'xml params', 99232, 0, 0, false);
        Cell(Observer, 'pdf C', 'pdf', 99232, 0, 0, false);
        Cell(Observer, 'word C', 'word', 99232, 0, 0, false);
        Cell(Observer, 'excel C', 'excel', 99232, 0, 0, false);
        Cell(Observer, 'html C', 'html', 99232, 0, 0, false);
        Observer.Finish();
    end;

    [Test]
    procedure Matrix_W()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'xml W', 'xml', 99233, 0, 0, false);
        Cell(Observer, 'xml params W', 'xml params', 99233, 0, 0, false);
        Cell(Observer, 'pdf W', 'pdf', 99233, 0, 0, false);
        Cell(Observer, 'word W', 'word', 99233, 0, 0, false);
        Cell(Observer, 'excel W', 'excel', 99233, 0, 0, false);
        Cell(Observer, 'html W', 'html', 99233, 0, 0, false);
        Observer.Finish();
    end;

    [Test]
    procedure Matrix_X()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'xml X', 'xml', 99234, 0, 0, false);
        Cell(Observer, 'xml params X', 'xml params', 99234, 0, 0, false);
        Cell(Observer, 'pdf X', 'pdf', 99234, 0, 0, false);
        Cell(Observer, 'word X', 'word', 99234, 0, 0, false);
        Cell(Observer, 'excel X', 'excel', 99234, 0, 0, false);
        Cell(Observer, 'html X', 'html', 99234, 0, 0, false);
        Observer.Finish();
    end;

    [Test]
    procedure Matrix_PA()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'xml PA', 'xml', 99235, 0, 0, false);
        Cell(Observer, 'xml params PA', 'xml params', 99235, 0, 0, false);
        Cell(Observer, 'pdf PA', 'pdf', 99235, 0, 0, false);
        Cell(Observer, 'word PA', 'word', 99235, 0, 0, false);
        Cell(Observer, 'excel PA', 'excel', 99235, 0, 0, false);
        Cell(Observer, 'html PA', 'html', 99235, 0, 0, false);
        Observer.Finish();
    end;
}

