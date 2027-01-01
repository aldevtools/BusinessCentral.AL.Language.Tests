// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained reports 99588-99594, codeunits 99595-99597; SH Trace (codeunit 53001)
//   the stream tests use codeunit 68870, "Temp Blob" and "Base64 Convert" (System Application).
// Probe: observe probe (al-runner issue 10221, 2026-12-03): a standalone app first, then this file, on local BC 27.5, 28.5 and 29.0;
//   every literal asserted by the tests from Xml_NoLayout to Matrix_PA is what the BC service tier produced. Corpus CI confirms it.
// Facts: a static report call (by number) raises SubstituteReport (codeunit "Reporting Triggers") and ReportManagement's OnAfterSubstituteReport
//   for every layout kind: Report.SaveAs as Xml (with and without request parameters), Pdf, Word, Excel and Html, of reports with no layout,
//   an RDLC, a Word and an Excel layout and of processing-only reports (RunMode SaveAs), Report.Print of a processing-only report with
//   UseSystemPrinter (RunMode Print) and Report.Execute (RunMode Execute). OnAfterSubstituteReport runs first; a NewReportId it sets is the
//   input of the SubstituteReport subscriber. After a swap the target report runs instead of the source (its own triggers, its dataset, its
//   layout errors). The variable SaveAs raises no SubstituteReport. OnDocumentReady follows a dataset or a rendered document; a SaveAs that
//   fails (no valid layout, format not supported by the layout, processing-only) raises no runtime error: it returns false, its text is the
//   last error, and OnDocumentReady is not raised. Report.Execute of a report without a layout raises the no-valid-layout error.
//   The stream tests read the whole DocumentStream of ReportManagement.OnAfterDocumentReady after a static Xml SaveAs of a report with no
//   layout and of one with an RDLC layout. The head of the DocumentStream of "Reporting Triggers".OnDocumentReady is read by
//   datatypes/report/execute/LTREVMoreForms.Codeunit.al. "saved bytes are unsubscribed bytes" compares two saves without the clock values
//   of the dataset header (DateAndTime, Year, MonthNumber, DayNumber, Hour, Minute): each SaveAs reads the clock again (local BC 28.5,
//   standalone app: 5 of 39 saves made 100 ms apart differ from the one before, in DateAndTime).
//   Related pins: reports/Y14ReportSubstitute.al, datatypes/report/data-type/PeVTests.al, events/platform-triggers/ReportEventsMoreCallForms.al.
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
        Log: Codeunit "SH Trace";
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
        Log: Codeunit "SH Trace";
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
        Log: Codeunit "SH Trace";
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
        Log: Codeunit "SH Trace";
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
            LayoutFile = './reports/LtSrsWord_LTSRSWordW.docx';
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


codeunit 99595 "LT SRS Subs"
{
    EventSubscriberInstance = Manual;
    var
        Log: Codeunit "SH Trace";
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

// local object: it reads the whole DocumentStream; a subscriber in codeunit 99595 would add lines to the logs the other tests assert
codeunit 68870 "LT SRS Stream Subs"
{
    EventSubscriberInstance = Manual;
    var
        StreamCopy: Codeunit "Temp Blob";
        CallLog: Text;
        ReadLength: Integer;

    procedure Calls(): Text
    begin
        exit(CallLog);
    end;

    procedure StreamLength(): Integer
    begin
        exit(ReadLength);
    end;

    procedure StreamBase64(): Text
    var
        Base64: Codeunit "Base64 Convert";
        InStr: InStream;
    begin
        if not StreamCopy.HasValue() then
            exit('');
        StreamCopy.CreateInStream(InStr);
        exit(Base64.ToBase64(InStr));
    end;

    // the first three bytes, then the first 38 characters read as UTF-8
    procedure StreamHead(): Text
    var
        Bytes: InStream;
        Chars: InStream;
        OneByte: Byte;
        Number: Integer;
        Result: Text;
        Head: Text;
        i: Integer;
    begin
        if not StreamCopy.HasValue() then
            exit('none');
        StreamCopy.CreateInStream(Bytes);
        for i := 1 to 3 do begin
            Bytes.Read(OneByte);
            Number := OneByte;
            Result += Format(Number) + ' ';
        end;
        StreamCopy.CreateInStream(Chars, TextEncoding::UTF8);
        Chars.ReadText(Head, 38);
        exit(Result + '|' + Head);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentReady', '', false, false)]
    local procedure OnAfterReady(ObjectId: Integer; ObjectPayload: JsonObject; DocumentStream: InStream)
    var
        CopyOut: OutStream;
    begin
        CallLog += 'AfterReady(' + Format(ObjectId) + ');';
        ReadLength := DocumentStream.Length();
        StreamCopy.CreateOutStream(CopyOut);
        CopyStream(CopyOut, DocumentStream);
    end;
}

codeunit 99597 "LT SRS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SH Trace";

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
        Log.Reset();
        Cell(Observer, 'A nosub', 'xml', 99588, 0, 0, false);
        Cell(Observer, 'A to B sub', 'xml', 99588, 99588, 99589, false);
        Cell(Observer, 'A to B after', 'xml', 99588, 99588, 99589, true);
        Observer.Expect('A nosub ok', 'Yes');
        Observer.Expect('A nosub|text', '');
        Observer.Expect('A nosub|code', '');
        Observer.Expect('A nosub log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);A-init;Ready(99588);');
        Observer.Expect('A nosub out', 'saved=Yes|name="LT SRS NoLayout A" id="99588" lang|VALA');
        Observer.Expect('A to B sub ok', 'Yes');
        Observer.Expect('A to B sub|text', '');
        Observer.Expect('A to B sub|code', '');
        Observer.Expect('A to B sub log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);B-init;Ready(99589);');
        Observer.Expect('A to B sub out', 'saved=Yes|name="LT SRS NoLayout B" id="99589" lang|VALB');
        Observer.Expect('A to B after ok', 'Yes');
        Observer.Expect('A to B after|text', '');
        Observer.Expect('A to B after|code', '');
        Observer.Expect('A to B after log', 'After(99588,in=-1);Sub(99588,SaveAs,in=99589);B-init;Ready(99589);');
        Observer.Expect('A to B after out', 'saved=Yes|name="LT SRS NoLayout B" id="99589" lang|VALB');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_AcrossLayouts()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Cell(Observer, 'A to C', 'xml', 99588, 99588, 99590, false);
        Cell(Observer, 'C to A', 'xml', 99590, 99590, 99588, false);
        Cell(Observer, 'W to A', 'xml', 99591, 99591, 99588, false);
        Cell(Observer, 'W to C', 'xml', 99591, 99591, 99590, false);
        Cell(Observer, 'X to A', 'xml', 99592, 99592, 99588, false);
        Cell(Observer, 'X nosub', 'xml', 99592, 0, 0, false);
        Cell(Observer, 'A to procOnly', 'xml', 99588, 99588, 99593, false);
        Observer.Expect('A to C ok', 'Yes');
        Observer.Expect('A to C|text', '');
        Observer.Expect('A to C|code', '');
        Observer.Expect('A to C log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);Ready(99590);');
        Observer.Expect('A to C out', 'saved=Yes|name="LT SRS Rdlc C" id="99590" language|AMMARK');
        Observer.Expect('C to A ok', 'Yes');
        Observer.Expect('C to A|text', '');
        Observer.Expect('C to A|code', '');
        Observer.Expect('C to A log', 'After(99590,in=-1);Sub(99590,SaveAs,in=-1);A-init;Ready(99588);');
        Observer.Expect('C to A out', 'saved=Yes|name="LT SRS NoLayout A" id="99588" lang|VALA');
        Observer.Expect('W to A ok', 'Yes');
        Observer.Expect('W to A|text', '');
        Observer.Expect('W to A|code', '');
        Observer.Expect('W to A log', 'After(99591,in=-1);Sub(99591,SaveAs,in=-1);A-init;Ready(99588);');
        Observer.Expect('W to A out', 'saved=Yes|name="LT SRS NoLayout A" id="99588" lang|VALA');
        Observer.Expect('W to C ok', 'Yes');
        Observer.Expect('W to C|text', '');
        Observer.Expect('W to C|code', '');
        Observer.Expect('W to C log', 'After(99591,in=-1);Sub(99591,SaveAs,in=-1);Ready(99590);');
        Observer.Expect('W to C out', 'saved=Yes|name="LT SRS Rdlc C" id="99590" language|AMMARK');
        Observer.Expect('X to A ok', 'Yes');
        Observer.Expect('X to A|text', '');
        Observer.Expect('X to A|code', '');
        Observer.Expect('X to A log', 'After(99592,in=-1);Sub(99592,SaveAs,in=-1);A-init;Ready(99588);');
        Observer.Expect('X to A out', 'saved=Yes|name="LT SRS NoLayout A" id="99588" lang|VALA');
        Observer.Expect('X nosub ok', 'Yes');
        Observer.Expect('X nosub|text', '');
        Observer.Expect('X nosub|code', '');
        Observer.Expect('X nosub log', 'After(99592,in=-1);Sub(99592,SaveAs,in=-1);Ready(99592);');
        Observer.Expect('X nosub out', 'saved=Yes|name="LT SRS Excel X" id="99592" languag|AMMARK');
        Observer.Expect('A to procOnly ok', 'Yes');
        Observer.Expect('A to procOnly|text', 'Report 99593 is a processing-only report. Output cannot be rendered and saved to a file.');
        Observer.Expect('A to procOnly|code', 'ReportProcessingOnly');
        Observer.Expect('A to procOnly log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);');
        Observer.Expect('A to procOnly out', 'saved=No|nohead:');
        Observer.Verify();
    end;

    [Test]
    procedure Xml_Variable()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Cell(Observer, 'var A to B', 'xml var', 99588, 99588, 99589, false);
        Observer.Expect('var A to B ok', 'Yes');
        Observer.Expect('var A to B|text', '');
        Observer.Expect('var A to B|code', '');
        Observer.Expect('var A to B log', 'A-init;Ready(99588);');
        Observer.Expect('var A to B out', 'saved=Yes|name="LT SRS NoLayout A" id="99588" lang|VALA');
        Observer.Verify();
    end;

    [Test]
    procedure Render_NoLayout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Cell(Observer, 'pdf A nosub', 'pdf', 99588, 0, 0, false);
        Cell(Observer, 'pdf A to B', 'pdf', 99588, 99588, 99589, false);
        Cell(Observer, 'pdf A to W', 'pdf', 99588, 99588, 99591, false);
        Cell(Observer, 'word A to B', 'word', 99588, 99588, 99589, false);
        Cell(Observer, 'excel A to B', 'excel', 99588, 99588, 99589, false);
        Cell(Observer, 'html A to B', 'html', 99588, 99588, 99589, false);
        Observer.Expect('pdf A nosub ok', 'Yes');
        Observer.Expect('pdf A nosub|text', 'Report 99588 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('pdf A nosub|code', 'ReportNoLayout');
        Observer.Expect('pdf A nosub log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);A-init;');
        Observer.Expect('pdf A nosub out', 'saved=No|len>0=No');
        Observer.Expect('pdf A to B ok', 'Yes');
        Observer.Expect('pdf A to B|text', 'Report 99589 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('pdf A to B|code', 'ReportNoLayout');
        Observer.Expect('pdf A to B log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);B-init;');
        Observer.Expect('pdf A to B out', 'saved=No|len>0=No');
        Observer.Expect('pdf A to W ok', 'Yes');
        Observer.Expect('pdf A to W|text', '');
        Observer.Expect('pdf A to W|code', '');
        Observer.Expect('pdf A to W log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);Ready(99591);');
        Observer.Expect('pdf A to W out', 'saved=Yes|len>0=Yes');
        Observer.Expect('word A to B ok', 'Yes');
        Observer.Expect('word A to B|text', 'Report 99589 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('word A to B|code', 'ReportNoLayout');
        Observer.Expect('word A to B log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);B-init;');
        Observer.Expect('word A to B out', 'saved=No|len>0=No');
        Observer.Expect('excel A to B ok', 'Yes');
        Observer.Expect('excel A to B|text', 'Report 99589 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('excel A to B|code', 'ReportNoLayout');
        Observer.Expect('excel A to B log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);B-init;');
        Observer.Expect('excel A to B out', 'saved=No|len>0=No');
        Observer.Expect('html A to B ok', 'Yes');
        Observer.Expect('html A to B|text', 'Report 99589 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('html A to B|code', 'ReportNoLayout');
        Observer.Expect('html A to B log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);B-init;');
        Observer.Expect('html A to B out', 'saved=No|len>0=No');
        Observer.Verify();
    end;

    [Test]
    procedure Render_WordSource()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Cell(Observer, 'pdf W to A', 'pdf', 99591, 99591, 99588, false);
        Cell(Observer, 'word W to X', 'word', 99591, 99591, 99592, false);
        Cell(Observer, 'excel X to W', 'excel', 99592, 99592, 99591, false);
        Observer.Expect('pdf W to A ok', 'Yes');
        Observer.Expect('pdf W to A|text', 'Report 99588 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('pdf W to A|code', 'ReportNoLayout');
        Observer.Expect('pdf W to A log', 'After(99591,in=-1);Sub(99591,SaveAs,in=-1);A-init;');
        Observer.Expect('pdf W to A out', 'saved=No|len>0=No');
        Observer.Expect('word W to X ok', 'Yes');
        Observer.Expect('word W to X|text', 'The Word output format is not supported by the current report layout format.');
        Observer.Expect('word W to X|code', 'ReportUnsupportedFormat');
        Observer.Expect('word W to X log', 'After(99591,in=-1);Sub(99591,SaveAs,in=-1);');
        Observer.Expect('word W to X out', 'saved=No|len>0=No');
        Observer.Expect('excel X to W ok', 'Yes');
        Observer.Expect('excel X to W|text', 'The Excel output format is not supported by the current report layout format.');
        Observer.Expect('excel X to W|code', 'ReportUnsupportedFormat');
        Observer.Expect('excel X to W log', 'After(99592,in=-1);Sub(99592,SaveAs,in=-1);');
        Observer.Expect('excel X to W out', 'saved=No|len>0=No');
        Observer.Verify();
    end;

    [Test]
    procedure Print_ProcOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Cell(Observer, 'print PA nosub', 'print', 99593, 0, 0, false);
        Cell(Observer, 'print PA to PB', 'print', 99593, 99593, 99594, false);
        Observer.Expect('print PA nosub ok', 'Yes');
        Observer.Expect('print PA nosub|text', '');
        Observer.Expect('print PA nosub|code', '');
        Observer.Expect('print PA nosub log', 'After(99593,in=-1);Sub(99593,Print,in=-1);PA-pre;');
        Observer.Expect('print PA nosub out', 'saved=Yes|len>0=No');
        Observer.Expect('print PA to PB ok', 'Yes');
        Observer.Expect('print PA to PB|text', '');
        Observer.Expect('print PA to PB|code', '');
        Observer.Expect('print PA to PB log', 'After(99593,in=-1);Sub(99593,Print,in=-1);PB-pre;');
        Observer.Expect('print PA to PB out', 'saved=Yes|len>0=No');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_NoLayout()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Cell(Observer, 'execute A to B', 'execute', 99588, 99588, 99589, false);
        Observer.Expect('execute A to B ok', 'No');
        Observer.Expect('execute A to B|text', 'Report 99589 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('execute A to B|code', 'ReportNoLayout');
        Observer.Expect('execute A to B log', 'After(99588,in=-1);Sub(99588,Execute,in=-1);B-init;');
        Observer.Expect('execute A to B out', '');
        Observer.Verify();
    end;


    [Test]
    procedure Matrix_A()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Cell(Observer, 'xml A', 'xml', 99588, 0, 0, false);
        Cell(Observer, 'xml params A', 'xml params', 99588, 0, 0, false);
        Cell(Observer, 'pdf A', 'pdf', 99588, 0, 0, false);
        Cell(Observer, 'word A', 'word', 99588, 0, 0, false);
        Cell(Observer, 'excel A', 'excel', 99588, 0, 0, false);
        Cell(Observer, 'html A', 'html', 99588, 0, 0, false);
        Observer.Expect('xml A ok', 'Yes');
        Observer.Expect('xml A|text', '');
        Observer.Expect('xml A|code', '');
        Observer.Expect('xml A log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);A-init;Ready(99588);');
        Observer.Expect('xml A out', 'saved=Yes|name="LT SRS NoLayout A" id="99588" lang|VALA');
        Observer.Expect('xml params A ok', 'Yes');
        Observer.Expect('xml params A|text', '');
        Observer.Expect('xml params A|code', '');
        Observer.Expect('xml params A log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);A-init;Ready(99588);');
        Observer.Expect('xml params A out', 'saved=Yes|len>0=Yes');
        Observer.Expect('pdf A ok', 'Yes');
        Observer.Expect('pdf A|text', 'Report 99588 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('pdf A|code', 'ReportNoLayout');
        Observer.Expect('pdf A log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);A-init;');
        Observer.Expect('pdf A out', 'saved=No|len>0=No');
        Observer.Expect('word A ok', 'Yes');
        Observer.Expect('word A|text', 'Report 99588 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('word A|code', 'ReportNoLayout');
        Observer.Expect('word A log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);A-init;');
        Observer.Expect('word A out', 'saved=No|len>0=No');
        Observer.Expect('excel A ok', 'Yes');
        Observer.Expect('excel A|text', 'Report 99588 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('excel A|code', 'ReportNoLayout');
        Observer.Expect('excel A log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);A-init;');
        Observer.Expect('excel A out', 'saved=No|len>0=No');
        Observer.Expect('html A ok', 'Yes');
        Observer.Expect('html A|text', 'Report 99588 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
        Observer.Expect('html A|code', 'ReportNoLayout');
        Observer.Expect('html A log', 'After(99588,in=-1);Sub(99588,SaveAs,in=-1);A-init;');
        Observer.Expect('html A out', 'saved=No|len>0=No');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_C()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Cell(Observer, 'xml C', 'xml', 99590, 0, 0, false);
        Cell(Observer, 'xml params C', 'xml params', 99590, 0, 0, false);
        Cell(Observer, 'pdf C', 'pdf', 99590, 0, 0, false);
        Cell(Observer, 'word C', 'word', 99590, 0, 0, false);
        Cell(Observer, 'excel C', 'excel', 99590, 0, 0, false);
        Cell(Observer, 'html C', 'html', 99590, 0, 0, false);
        Observer.Expect('xml C ok', 'Yes');
        Observer.Expect('xml C|text', '');
        Observer.Expect('xml C|code', '');
        Observer.Expect('xml C log', 'After(99590,in=-1);Sub(99590,SaveAs,in=-1);Ready(99590);');
        Observer.Expect('xml C out', 'saved=Yes|name="LT SRS Rdlc C" id="99590" language|AMMARK');
        Observer.Expect('xml params C ok', 'Yes');
        Observer.Expect('xml params C|text', '');
        Observer.Expect('xml params C|code', '');
        Observer.Expect('xml params C log', 'After(99590,in=-1);Sub(99590,SaveAs,in=-1);Ready(99590);');
        Observer.Expect('xml params C out', 'saved=Yes|len>0=Yes');
        Observer.Expect('pdf C ok', 'Yes');
        Observer.Expect('pdf C|text', '');
        Observer.Expect('pdf C|code', '');
        Observer.Expect('pdf C log', 'After(99590,in=-1);Sub(99590,SaveAs,in=-1);Ready(99590);');
        Observer.Expect('pdf C out', 'saved=Yes|len>0=Yes');
        Observer.Expect('word C ok', 'Yes');
        Observer.Expect('word C|text', '');
        Observer.Expect('word C|code', '');
        Observer.Expect('word C log', 'After(99590,in=-1);Sub(99590,SaveAs,in=-1);Ready(99590);');
        Observer.Expect('word C out', 'saved=Yes|len>0=Yes');
        Observer.Expect('excel C ok', 'Yes');
        Observer.Expect('excel C|text', '');
        Observer.Expect('excel C|code', '');
        Observer.Expect('excel C log', 'After(99590,in=-1);Sub(99590,SaveAs,in=-1);Ready(99590);');
        Observer.Expect('excel C out', 'saved=Yes|len>0=Yes');
        Observer.Expect('html C ok', 'Yes');
        Observer.Expect('html C|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('html C|code', 'ReportUnsupportedFormat');
        Observer.Expect('html C log', 'After(99590,in=-1);Sub(99590,SaveAs,in=-1);');
        Observer.Expect('html C out', 'saved=No|len>0=No');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_W()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Cell(Observer, 'xml W', 'xml', 99591, 0, 0, false);
        Cell(Observer, 'xml params W', 'xml params', 99591, 0, 0, false);
        Cell(Observer, 'pdf W', 'pdf', 99591, 0, 0, false);
        Cell(Observer, 'word W', 'word', 99591, 0, 0, false);
        Cell(Observer, 'excel W', 'excel', 99591, 0, 0, false);
        Cell(Observer, 'html W', 'html', 99591, 0, 0, false);
        Observer.Expect('xml W ok', 'Yes');
        Observer.Expect('xml W|text', '');
        Observer.Expect('xml W|code', '');
        Observer.Expect('xml W log', 'After(99591,in=-1);Sub(99591,SaveAs,in=-1);Ready(99591);');
        Observer.Expect('xml W out', 'saved=Yes|name="LT SRS Word W" id="99591" language|AMMARK');
        Observer.Expect('xml params W ok', 'Yes');
        Observer.Expect('xml params W|text', '');
        Observer.Expect('xml params W|code', '');
        Observer.Expect('xml params W log', 'After(99591,in=-1);Sub(99591,SaveAs,in=-1);Ready(99591);');
        Observer.Expect('xml params W out', 'saved=Yes|len>0=Yes');
        Observer.Expect('pdf W ok', 'Yes');
        Observer.Expect('pdf W|text', '');
        Observer.Expect('pdf W|code', '');
        Observer.Expect('pdf W log', 'After(99591,in=-1);Sub(99591,SaveAs,in=-1);Ready(99591);');
        Observer.Expect('pdf W out', 'saved=Yes|len>0=Yes');
        Observer.Expect('word W ok', 'Yes');
        Observer.Expect('word W|text', '');
        Observer.Expect('word W|code', '');
        Observer.Expect('word W log', 'After(99591,in=-1);Sub(99591,SaveAs,in=-1);Ready(99591);');
        Observer.Expect('word W out', 'saved=Yes|len>0=Yes');
        Observer.Expect('excel W ok', 'Yes');
        Observer.Expect('excel W|text', 'The Excel output format is not supported by the current report layout format.');
        Observer.Expect('excel W|code', 'ReportUnsupportedFormat');
        Observer.Expect('excel W log', 'After(99591,in=-1);Sub(99591,SaveAs,in=-1);');
        Observer.Expect('excel W out', 'saved=No|len>0=No');
        Observer.Expect('html W ok', 'Yes');
        Observer.Expect('html W|text', '');
        Observer.Expect('html W|code', '');
        Observer.Expect('html W log', 'After(99591,in=-1);Sub(99591,SaveAs,in=-1);Ready(99591);');
        Observer.Expect('html W out', 'saved=Yes|len>0=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_X()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Cell(Observer, 'xml X', 'xml', 99592, 0, 0, false);
        Cell(Observer, 'xml params X', 'xml params', 99592, 0, 0, false);
        Cell(Observer, 'pdf X', 'pdf', 99592, 0, 0, false);
        Cell(Observer, 'word X', 'word', 99592, 0, 0, false);
        Cell(Observer, 'excel X', 'excel', 99592, 0, 0, false);
        Cell(Observer, 'html X', 'html', 99592, 0, 0, false);
        Observer.Expect('xml X ok', 'Yes');
        Observer.Expect('xml X|text', '');
        Observer.Expect('xml X|code', '');
        Observer.Expect('xml X log', 'After(99592,in=-1);Sub(99592,SaveAs,in=-1);Ready(99592);');
        Observer.Expect('xml X out', 'saved=Yes|name="LT SRS Excel X" id="99592" languag|AMMARK');
        Observer.Expect('xml params X ok', 'Yes');
        Observer.Expect('xml params X|text', '');
        Observer.Expect('xml params X|code', '');
        Observer.Expect('xml params X log', 'After(99592,in=-1);Sub(99592,SaveAs,in=-1);Ready(99592);');
        Observer.Expect('xml params X out', 'saved=Yes|len>0=Yes');
        Observer.Expect('pdf X ok', 'Yes');
        Observer.Expect('pdf X|text', 'The Pdf output format is not supported by the current report layout format.');
        Observer.Expect('pdf X|code', 'ReportUnsupportedFormat');
        Observer.Expect('pdf X log', 'After(99592,in=-1);Sub(99592,SaveAs,in=-1);');
        Observer.Expect('pdf X out', 'saved=No|len>0=No');
        Observer.Expect('word X ok', 'Yes');
        Observer.Expect('word X|text', 'The Word output format is not supported by the current report layout format.');
        Observer.Expect('word X|code', 'ReportUnsupportedFormat');
        Observer.Expect('word X log', 'After(99592,in=-1);Sub(99592,SaveAs,in=-1);');
        Observer.Expect('word X out', 'saved=No|len>0=No');
        Observer.Expect('excel X ok', 'Yes');
        Observer.Expect('excel X|text', '');
        Observer.Expect('excel X|code', '');
        Observer.Expect('excel X log', 'After(99592,in=-1);Sub(99592,SaveAs,in=-1);Ready(99592);');
        Observer.Expect('excel X out', 'saved=Yes|len>0=Yes');
        Observer.Expect('html X ok', 'Yes');
        Observer.Expect('html X|text', 'The Html output format is not supported by the current report layout format.');
        Observer.Expect('html X|code', 'ReportUnsupportedFormat');
        Observer.Expect('html X log', 'After(99592,in=-1);Sub(99592,SaveAs,in=-1);');
        Observer.Expect('html X out', 'saved=No|len>0=No');
        Observer.Verify();
    end;

    [Test]
    procedure Matrix_PA()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Cell(Observer, 'xml PA', 'xml', 99593, 0, 0, false);
        Cell(Observer, 'xml params PA', 'xml params', 99593, 0, 0, false);
        Cell(Observer, 'pdf PA', 'pdf', 99593, 0, 0, false);
        Cell(Observer, 'word PA', 'word', 99593, 0, 0, false);
        Cell(Observer, 'excel PA', 'excel', 99593, 0, 0, false);
        Cell(Observer, 'html PA', 'html', 99593, 0, 0, false);
        Observer.Expect('xml PA ok', 'Yes');
        Observer.Expect('xml PA|text', 'Report 99593 is a processing-only report. Output cannot be rendered and saved to a file.');
        Observer.Expect('xml PA|code', 'ReportProcessingOnly');
        Observer.Expect('xml PA log', 'After(99593,in=-1);Sub(99593,SaveAs,in=-1);');
        Observer.Expect('xml PA out', 'saved=No|nohead:');
        Observer.Expect('xml params PA ok', 'Yes');
        Observer.Expect('xml params PA|text', 'Report 99593 is a processing-only report. Output cannot be rendered and saved to a file.');
        Observer.Expect('xml params PA|code', 'ReportProcessingOnly');
        Observer.Expect('xml params PA log', 'After(99593,in=-1);Sub(99593,SaveAs,in=-1);');
        Observer.Expect('xml params PA out', 'saved=No|len>0=No');
        Observer.Expect('pdf PA ok', 'Yes');
        Observer.Expect('pdf PA|text', 'Report 99593 is a processing-only report. Output cannot be rendered and saved to a file.');
        Observer.Expect('pdf PA|code', 'ReportProcessingOnly');
        Observer.Expect('pdf PA log', 'After(99593,in=-1);Sub(99593,SaveAs,in=-1);');
        Observer.Expect('pdf PA out', 'saved=No|len>0=No');
        Observer.Expect('word PA ok', 'Yes');
        Observer.Expect('word PA|text', 'Report 99593 is a processing-only report. Output cannot be rendered and saved to a file.');
        Observer.Expect('word PA|code', 'ReportProcessingOnly');
        Observer.Expect('word PA log', 'After(99593,in=-1);Sub(99593,SaveAs,in=-1);');
        Observer.Expect('word PA out', 'saved=No|len>0=No');
        Observer.Expect('excel PA ok', 'Yes');
        Observer.Expect('excel PA|text', 'Report 99593 is a processing-only report. Output cannot be rendered and saved to a file.');
        Observer.Expect('excel PA|code', 'ReportProcessingOnly');
        Observer.Expect('excel PA log', 'After(99593,in=-1);Sub(99593,SaveAs,in=-1);');
        Observer.Expect('excel PA out', 'saved=No|len>0=No');
        Observer.Expect('html PA ok', 'Yes');
        Observer.Expect('html PA|text', 'Report 99593 is a processing-only report. Output cannot be rendered and saved to a file.');
        Observer.Expect('html PA|code', 'ReportProcessingOnly');
        Observer.Expect('html PA log', 'After(99593,in=-1);Sub(99593,SaveAs,in=-1);');
        Observer.Expect('html PA out', 'saved=No|len>0=No');
        Observer.Verify();
    end;

    local procedure SaveXml(Id: Integer; var Saved: Boolean; var Length: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Base64: Codeunit "Base64 Convert";
        OutStr: OutStream;
        InStr: InStream;
    begin
        TempBlob.CreateOutStream(OutStr);
        Saved := Report.SaveAs(Id, '', ReportFormat::Xml, OutStr);
        Length := TempBlob.Length();
        TempBlob.CreateInStream(InStr);
        exit(Base64.ToBase64(InStr));
    end;

    local procedure StreamCells(var Observer: Codeunit "Probe Observer"; Id: Integer)
    var
        StreamSubs: Codeunit "LT SRS Stream Subs";
        Unsubscribed: Text;
        Subscribed: Text;
        Saved: Boolean;
        Length: Integer;
    begin
        Log.Reset();
        Commit();
        Unsubscribed := SaveXml(Id, Saved, Length);
        Observer.Observe('unbound', 'saved=' + Format(Saved) + '|calls=' + StreamSubs.Calls());
        BindSubscription(StreamSubs);
        Subscribed := SaveXml(Id, Saved, Length);
        UnbindSubscription(StreamSubs);
        Observer.Observe('bound', 'saved=' + Format(Saved) + '|calls=' + StreamSubs.Calls());
        Observer.Observe('stream length is saved length', Format(StreamSubs.StreamLength() = Length));
        Observer.Observe('stream bytes are saved bytes', Format(StreamSubs.StreamBase64() = Subscribed));
        Observer.Observe('stream head', StreamSubs.StreamHead());
        Observer.Observe('saved bytes are unsubscribed bytes', Format(WithoutClock(Subscribed) = WithoutClock(Unsubscribed)));
    end;

    // The text of a saved Xml (given as Base64, the byte order mark stays) with the clock values of the dataset header replaced by x.
    // Each SaveAs reads the clock again and DateAndTime counts seconds, so two saves can differ there and nowhere else.
    local procedure WithoutClock(SavedBase64: Text): Text
    var
        Base64: Codeunit "Base64 Convert";
        Xml: Text;
    begin
        Xml := Base64.FromBase64(SavedBase64);
        Xml := MaskElement(Xml, 'DateAndTime');
        Xml := MaskElement(Xml, 'Year');
        Xml := MaskElement(Xml, 'MonthNumber');
        Xml := MaskElement(Xml, 'DayNumber');
        Xml := MaskElement(Xml, 'Hour');
        Xml := MaskElement(Xml, 'Minute');
        exit(Xml);
    end;

    // Xml with the content of the first <Tag> element replaced by x.
    local procedure MaskElement(Xml: Text; Tag: Text): Text
    var
        StartAt: Integer;
        EndAt: Integer;
    begin
        StartAt := Xml.IndexOf('<' + Tag + '>');
        EndAt := Xml.IndexOf('</' + Tag + '>');
        if (StartAt = 0) or (EndAt < StartAt) then
            exit(Xml);
        exit(Xml.Substring(1, StartAt + StrLen(Tag) + 1) + 'x' + Xml.Substring(EndAt));
    end;

    [Test]
    procedure ReportManagement_OnAfterDocumentReady_XmlSaveAsNoLayout_StreamHoldsSavedBytes()
    // CLAIM: a static Xml SaveAs of a report with no layout raises ReportManagement.OnAfterDocumentReady, and its DocumentStream has the
    //   length and the bytes that SaveAs writes (Matrix_A pins the call of "Reporting Triggers".OnDocumentReady, not its stream)
    var
        Observer: Codeunit "Probe Observer";
    begin
        StreamCells(Observer, 99588);
        Observer.Expect('unbound', 'saved=Yes|calls=');
        Observer.Expect('bound', 'saved=Yes|calls=AfterReady(99588);');
        Observer.Expect('stream length is saved length', 'Yes');
        Observer.Expect('stream bytes are saved bytes', 'Yes');
        Observer.Expect('stream head', '239 187 191 |<?xml version="1.0" standalone="yes"?>');
        Observer.Expect('saved bytes are unsubscribed bytes', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ReportManagement_OnAfterDocumentReady_XmlSaveAsRdlcLayout_StreamHoldsSavedBytes()
    // CLAIM: a static Xml SaveAs of a report with an RDLC layout raises ReportManagement.OnAfterDocumentReady, and its DocumentStream has
    //   the length and the bytes that SaveAs writes (Matrix_C pins the call of "Reporting Triggers".OnDocumentReady, not its stream)
    var
        Observer: Codeunit "Probe Observer";
    begin
        StreamCells(Observer, 99590);
        Observer.Expect('unbound', 'saved=Yes|calls=');
        Observer.Expect('bound', 'saved=Yes|calls=AfterReady(99590);');
        Observer.Expect('stream length is saved length', 'Yes');
        Observer.Expect('stream bytes are saved bytes', 'Yes');
        Observer.Expect('stream head', '239 187 191 |<?xml version="1.0" standalone="yes"?>');
        Observer.Expect('saved bytes are unsubscribed bytes', 'Yes');
        Observer.Verify();
    end;
}
