// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-execute-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); self-contained table 91554, report 91555, test codeunit 91556
// Probe (al-runner issue 6446, writer Y12): Report.Execute(Parameters) on a report whose request page has an OnInit trigger. The trigger order, the
// value OnInit sees for a control the parameters name, that value in OnOpenPage and OnPreReport, and a control the parameters do not name (it
// keeps the value OnInit gave it). Plain Execute and SetTableView + Execute. RptRequestPage.al (RunRequestPage_ThenExecute_AppliesValues) pins
// the same order for parameters that name every control.

table 91554 "LT Y12 RPI Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; No; Integer) { }
    }
    keys
    {
        key(PK; No) { Clustered = true; }
    }
}

report 91555 "LT Y12 RPI Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(R; "LT Y12 RPI Row")
        {
            trigger OnPreDataItem()
            begin
                Log += 'OnPreDataItem(' + R.GetFilters() + ');';
            end;

            trigger OnAfterGetRecord()
            begin
                Log += 'row ' + Format(R.No) + ';';
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(ValControl; Val) { ApplicationArea = All; }
                field(OtherControl; Other) { ApplicationArea = All; }
            }
        }

        trigger OnInit()
        begin
            SeenInInit := Val;
            Val := 'INIT';
            Other := 'INIT';
            Log += 'OnInit;';
        end;

        trigger OnOpenPage()
        begin
            Log += 'OnOpenPage(' + Val + '|' + Other + ');';
        end;

        trigger OnClosePage()
        begin
            Log += 'OnClosePage(' + Val + ');';
        end;
    }

    trigger OnInitReport()
    begin
        Log += 'OnInitReport(' + Val + ');';
    end;

    trigger OnPreReport()
    begin
        Log += 'OnPreReport;';
        AtPre := Val;
        OtherAtPre := Other;
    end;

    var
        Val, Other, SeenInInit, AtPre, OtherAtPre : Text[30];
        Log: Text;

    procedure Result(): Text
    begin
        exit(StrSubstNo('seenInInit=[%1] atPre=[%2] otherAtPre=[%3] log=%4', SeenInInit, AtPre, OtherAtPre, Log));
    end;
}

codeunit 91556 "LT Y12 Execute OnInit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "LT Y12 RPI Row";
    begin
        Row.DeleteAll();
        Row.No := 1;
        Row.Insert();
        Row.No := 2;
        Row.Insert();
    end;

    local procedure Params(): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters name="LT Y12 RPI Report" id="91555"><Options><Field name="Val">PARAM</Field></Options></ReportParameters>');
    end;

    [Test]
    procedure Y12_Execute_ParamsAfterRequestPageOnInit()
    var
        A: Report "LT Y12 RPI Report";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        A.Execute(Params());
        Observer.Observe('plain', A.Result());
        Observer.Expect('plain', 'seenInInit=[] atPre=[PARAM] otherAtPre=[INIT] log=OnInitReport();OnInit;OnOpenPage(PARAM|INIT);OnClosePage(PARAM);OnPreReport;OnPreDataItem();row 1;row 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Y12_SetTableView_Execute_ParamsAfterRequestPageOnInit()
    var
        Row: Record "LT Y12 RPI Row";
        B: Report "LT Y12 RPI Report";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Row.SetRange(No, 2);
        B.SetTableView(Row);
        B.Execute(Params());
        Observer.Observe('settableview', B.Result());
        Observer.Expect('settableview', 'seenInInit=[] atPre=[PARAM] otherAtPre=[INIT] log=OnInitReport();OnInit;OnOpenPage(PARAM|INIT);OnClosePage(PARAM);OnPreReport;OnPreDataItem(No: 2);row 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Y12_Execute_EmptyParameters_OnInitValues()
    var
        C: Report "LT Y12 RPI Report";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        C.Execute('');
        Observer.Observe('empty', C.Result());
        Observer.Expect('empty', 'seenInInit=[] atPre=[INIT] otherAtPre=[INIT] log=OnInitReport();OnInit;OnPreReport;OnPreDataItem();row 1;row 2;');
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
    procedure RPS_Execute_DeclarationShapes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        RunAll(Observer, 'execute');
        Observer.Expect('utf-16 one line ok', 'Yes');
        Observer.Expect('utf-16 one line log', 'pre start=[2026-01-15] note=[init];');
        Observer.Expect('utf-8 one line ok', 'Yes');
        Observer.Expect('utf-8 one line log', 'pre start=[2026-01-15] note=[init];');
        Observer.Expect('no standalone ok', 'Yes');
        Observer.Expect('no standalone log', 'pre start=[2026-01-15] note=[init];');
        Observer.Expect('indented by hand ok', 'Yes');
        Observer.Expect('indented by hand log', 'pre start=[2026-01-15] note=[init];');
        Observer.Expect('WriteTo bare root ok', 'Yes');
        Observer.Expect('WriteTo bare root log', 'pre start=[2026-01-15] note=[];');
        Observer.Expect('WriteTo named root ok', 'Yes');
        Observer.Expect('WriteTo named root log', 'pre start=[2026-01-15] note=[];');
        Observer.Verify();
    end;

    var
        Log: Codeunit "LT RPStr Log";
        SetStartTxt: Label '<Field name="StartDate">2026-01-15</Field>', Locked = true;
        TemplateTxt: Label '<?xml version="1.0" standalone="yes"?><ReportParameters><Options><Field name="StartDate" /><Field name="NoteText" /></Options></ReportParameters>', Locked = true;
        NamedTemplateTxt: Label '<?xml version="1.0" standalone="yes"?><ReportParameters name="LT RPStr Rpt" id="76400"><Options><Field name="StartDate" /><Field name="NoteText" /></Options></ReportParameters>', Locked = true;
}
