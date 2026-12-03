// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained reports 99588-99594, codeunits 99595-99597
// Probe: observe probe (al-runner issue 10221, 2026-12-03): a standalone app first, then this file, on local BC 27.5, 28.5 and 29.0;
//   every literal asserted below is what the BC service tier produced. Corpus CI confirms it.
// Facts: a static report call (by number) raises SubstituteReport (codeunit "Reporting Triggers") and ReportManagement's OnAfterSubstituteReport
//   for every layout kind: Report.SaveAs as Xml (with and without request parameters), Pdf, Word, Excel and Html, of reports with no layout,
//   an RDLC, a Word and an Excel layout and of processing-only reports (RunMode SaveAs), Report.Print of a processing-only report with
//   UseSystemPrinter (RunMode Print) and Report.Execute (RunMode Execute). OnAfterSubstituteReport runs first; a NewReportId it sets is the
//   input of the SubstituteReport subscriber. After a swap the target report runs instead of the source (its own triggers, its dataset, its
//   layout errors). The variable SaveAs raises no SubstituteReport. OnDocumentReady follows a dataset or a rendered document; a call that
//   fails (no valid layout, format not supported by the layout, processing-only) returns false with the error as last error and raises none.
//   Related pins: reports/Y14ReportSubstitute.al, events/platform-triggers/PeVTests.al, events/platform-triggers/ReportEventsMoreCallForms.al.
// BC versions: 27, 28, 29

report 99588 "LT SRS NoLayout A"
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

report 99589 "LT SRS NoLayout B"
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

report 99593 "LT SRS ProcOnly Prn A"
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

report 99594 "LT SRS ProcOnly Prn B"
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

report 99590 "LT SRS Rdlc C"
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

report 99591 "LT SRS Word W"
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

report 99592 "LT SRS Excel X"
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


codeunit 99596 "LT SRS Log"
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
        R: Text;
    begin
        R := Text;
        Text := '';
        exit(R);
    end;
}

codeunit 99595 "LT SRS Subs"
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

codeunit 99597 "LT SRS Tests"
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
        // Only the Xml dataset is read back as text: a rendered document (Pdf, Word, Excel, Html) is binary.
        if Which in ['xml', 'xml var'] then begin
            TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
            InStr.Read(Output);
            Output := 'saved=' + Format(Saved) + '|' + Head(Output)
        end else
            Output := 'saved=' + Format(Saved) + '|len>0=' + Format(TempBlob.Length() > 0);
    end;

    local procedure Head(Xml: Text): Text
    var
        P: Integer;
        R: Text;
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

    local procedure Cell(var Observer: Codeunit "Probe Observer"; Name: Text; Which: Text; Id: Integer; FromId: Integer; ToId: Integer; UseAfter: Boolean)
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
        Cell(Observer, 'A nosub', 'xml', 99588, 0, 0, false);
        Cell(Observer, 'A to B sub', 'xml', 99588, 99588, 99589, false);
        Cell(Observer, 'A to B after', 'xml', 99588, 99588, 99589, true);
        Observer.Finish();
    end;

    [Test]
    procedure Xml_AcrossLayouts()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'A to C', 'xml', 99588, 99588, 99590, false);
        Cell(Observer, 'C to A', 'xml', 99590, 99590, 99588, false);
        Cell(Observer, 'W to A', 'xml', 99591, 99591, 99588, false);
        Cell(Observer, 'W to C', 'xml', 99591, 99591, 99590, false);
        Cell(Observer, 'X to A', 'xml', 99592, 99592, 99588, false);
        Cell(Observer, 'X nosub', 'xml', 99592, 0, 0, false);
        Cell(Observer, 'A to procOnly', 'xml', 99588, 99588, 99593, false);
        Observer.Finish();
    end;

    [Test]
    procedure Xml_Variable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'var A to B', 'xml var', 99588, 99588, 99589, false);
        Observer.Finish();
    end;

    [Test]
    procedure Render_NoLayout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'pdf A nosub', 'pdf', 99588, 0, 0, false);
        Cell(Observer, 'pdf A to B', 'pdf', 99588, 99588, 99589, false);
        Cell(Observer, 'pdf A to W', 'pdf', 99588, 99588, 99591, false);
        Cell(Observer, 'word A to B', 'word', 99588, 99588, 99589, false);
        Cell(Observer, 'excel A to B', 'excel', 99588, 99588, 99589, false);
        Cell(Observer, 'html A to B', 'html', 99588, 99588, 99589, false);
        Observer.Finish();
    end;

    [Test]
    procedure Render_WordSource()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'pdf W to A', 'pdf', 99591, 99591, 99588, false);
        Cell(Observer, 'word W to X', 'word', 99591, 99591, 99592, false);
        Cell(Observer, 'excel X to W', 'excel', 99592, 99592, 99591, false);
        Observer.Finish();
    end;

    [Test]
    procedure Print_ProcOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'print PA nosub', 'print', 99593, 0, 0, false);
        Cell(Observer, 'print PA to PB', 'print', 99593, 99593, 99594, false);
        Observer.Finish();
    end;

    [Test]
    procedure Execute_NoLayout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'execute A to B', 'execute', 99588, 99588, 99589, false);
        Observer.Finish();
    end;


    [Test]
    procedure Matrix_A()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'xml A', 'xml', 99588, 0, 0, false);
        Cell(Observer, 'xml params A', 'xml params', 99588, 0, 0, false);
        Cell(Observer, 'pdf A', 'pdf', 99588, 0, 0, false);
        Cell(Observer, 'word A', 'word', 99588, 0, 0, false);
        Cell(Observer, 'excel A', 'excel', 99588, 0, 0, false);
        Cell(Observer, 'html A', 'html', 99588, 0, 0, false);
        Observer.Finish();
    end;

    [Test]
    procedure Matrix_C()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'xml C', 'xml', 99590, 0, 0, false);
        Cell(Observer, 'xml params C', 'xml params', 99590, 0, 0, false);
        Cell(Observer, 'pdf C', 'pdf', 99590, 0, 0, false);
        Cell(Observer, 'word C', 'word', 99590, 0, 0, false);
        Cell(Observer, 'excel C', 'excel', 99590, 0, 0, false);
        Cell(Observer, 'html C', 'html', 99590, 0, 0, false);
        Observer.Finish();
    end;

    [Test]
    procedure Matrix_W()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'xml W', 'xml', 99591, 0, 0, false);
        Cell(Observer, 'xml params W', 'xml params', 99591, 0, 0, false);
        Cell(Observer, 'pdf W', 'pdf', 99591, 0, 0, false);
        Cell(Observer, 'word W', 'word', 99591, 0, 0, false);
        Cell(Observer, 'excel W', 'excel', 99591, 0, 0, false);
        Cell(Observer, 'html W', 'html', 99591, 0, 0, false);
        Observer.Finish();
    end;

    [Test]
    procedure Matrix_X()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'xml X', 'xml', 99592, 0, 0, false);
        Cell(Observer, 'xml params X', 'xml params', 99592, 0, 0, false);
        Cell(Observer, 'pdf X', 'pdf', 99592, 0, 0, false);
        Cell(Observer, 'word X', 'word', 99592, 0, 0, false);
        Cell(Observer, 'excel X', 'excel', 99592, 0, 0, false);
        Cell(Observer, 'html X', 'html', 99592, 0, 0, false);
        Observer.Finish();
    end;

    [Test]
    procedure Matrix_PA()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, 'xml PA', 'xml', 99593, 0, 0, false);
        Cell(Observer, 'xml params PA', 'xml params', 99593, 0, 0, false);
        Cell(Observer, 'pdf PA', 'pdf', 99593, 0, 0, false);
        Cell(Observer, 'word PA', 'word', 99593, 0, 0, false);
        Cell(Observer, 'excel PA', 'excel', 99593, 0, 0, false);
        Cell(Observer, 'html PA', 'html', 99593, 0, 0, false);
        Observer.Finish();
    end;
}

