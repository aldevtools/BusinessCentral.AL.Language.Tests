// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-request-pages
// Scope: in-scope
// Fixtures used: Probe Observer (69160), Temp Blob (System Application); SingleInstance log 53001 is used only by test codeunit 92731; SH Trace (codeunit 53001)
// Writer Y40 (2026-10-31): an xmlport whose request page has content (a field bound to a global of the xmlport, OnOpenPage and
// OnQueryClosePage triggers), the shape of the e-document xmlports Microsoft's tests export from code. Export and Import from code
// (static and instance, does the page open, what the global holds), Xmlport.Run with and without the request window and the
// instance Run (no handler can take an xmlport request page: TestRequestPage takes a report only, must-not-compile case 2513).
// Empty request page sections are xmlport/lt-ra-xmlport/RaXmlPortExport.al and platform/lt-ag-contoso/AgXmlPortImport.al.
// BC (CI 27.5/28.5/29.0, same values): Export and Import from code (instance and static) never open the request page and run with
//   the globals as code set them. Xmlport.Run(Id, false, false) runs without the page. Xmlport.Run(Id, true, false) and the instance
//   Run() open the page: OnInitXmlPort runs, then 'Unhandled UI: RequestPage 92728' (MissingUIHandler), also outside a TryFunction.
// OnInit of the request page (XPT RpInit xmlports) runs when the xmlport is set up, before OnInitXmlPort, with or without a request
//   window; OnOpenPage does not run when no handler takes the window. al-runner issue 11319.
// BC versions: 27 - 29
table 92726 "LT Y40 XRP Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

xmlport 92728 "LT Y40 XRP Export"
{
    Direction = Export;
    Format = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "LT P128 PE Row")
            {
                fieldelement(Id; Row.Id) { }
                fieldelement(Name; Row.Name) { }

                trigger OnPreXmlItem()
                begin
                    if OnlyId <> 0 then
                        Row.SetRange(Id, OnlyId);
                end;

                trigger OnAfterGetRecord()
                begin
                    Log.Add('row ' + Format(Row.Id));
                end;
            }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    ShowCaption = false;
                    field(OnlyIdCtl; OnlyId)
                    {
                        Caption = 'Only Id';
                    }
                }
            }
        }

        actions
        {
        }

        trigger OnOpenPage()
        begin
            Log.Add('rp-open only=' + Format(OnlyId));
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('rp-close ' + Format(CloseAction) + ' only=' + Format(OnlyId));
            exit(true);
        end;
    }

    trigger OnInitXmlPort()
    begin
        Log.Add('init');
    end;

    trigger OnPreXmlPort()
    begin
        Log.Add('pre only=' + Format(OnlyId));
    end;

    trigger OnPostXmlPort()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "SH Trace";
        OnlyId: Integer;

    procedure SetOnlyId(NewOnlyId: Integer)
    begin
        OnlyId := NewOnlyId;
    end;

    procedure GetOnlyId(): Integer
    begin
        exit(OnlyId);
    end;
}

xmlport 92729 "LT Y40 XRP Import"
{
    Direction = Import;
    Format = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "LT P128 PE Row")
            {
                fieldelement(Id; Row.Id) { }
                fieldelement(Name; Row.Name) { MinOccurs = Zero; }

                trigger OnBeforeInsertRecord()
                begin
                    if Row.Name = '' then
                        Row.Name := DefaultName;
                    Log.Add('insert ' + Format(Row.Id) + ' ' + Row.Name);
                end;
            }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(DefaultNameCtl; DefaultName)
                {
                    Caption = 'Default Name';
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('rp-open');
        end;
    }

    trigger OnPreXmlPort()
    begin
        Log.Add('pre default=' + DefaultName);
    end;

    var
        Log: Codeunit "SH Trace";
        DefaultName: Text[30];

    procedure SetDefaultName(NewName: Text[30])
    begin
        DefaultName := NewName;
    end;
}

// local object: the request page's OnInit and OnOpenPage triggers and their place next to OnInitXmlPort are what is measured
xmlport 68363 "XPT RpInit Export"
{
    Direction = Export;
    Format = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "LT P128 PE Row")
            {
                fieldelement(Id; Row.Id) { }
            }
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp-init');
        end;

        trigger OnOpenPage()
        begin
            Log.Add('rp-open');
        end;
    }

    trigger OnInitXmlPort()
    begin
        Log.Add('init');
    end;

    trigger OnPreXmlPort()
    begin
        Log.Add('pre');
    end;

    trigger OnPostXmlPort()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: an Error in the request page's OnInit shows whether it runs before OnInitXmlPort and before the request window
xmlport 68364 "XPT RpInit Error"
{
    Direction = Export;
    Format = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "LT P128 PE Row")
            {
                fieldelement(Id; Row.Id) { }
            }
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp-init');
            Error('rp-init error');
        end;
    }

    trigger OnInitXmlPort()
    begin
        Log.Add('init');
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: a Message in the request page's OnInit reaches a handler before the request window is asked for
xmlport 68365 "XPT RpInit Message"
{
    Direction = Export;
    Format = Xml;

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "LT P128 PE Row")
            {
                fieldelement(Id; Row.Id) { }
            }
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Message('rp-init message');
            Log.Add('rp-init');
        end;
    }

    trigger OnInitXmlPort()
    begin
        Log.Add('init');
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 92731 "LT Y40 XRP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SH Trace";
        ReceivedMessages: Text;

    local procedure Seed()
    var
        R: Record "LT P128 PE Row";
        I: Integer;
    begin
        R.DeleteAll();
        for I := 1 to 3 do begin
            R.Id := I;
            R.Name := 'n' + Format(I);
            R.Insert();
        end;
        Log.Take();
    end;

    local procedure Rows(): Text
    var
        R: Record "LT P128 PE Row";
        Result: Text;
    begin
        if R.FindSet() then
            repeat
                Result += Format(R.Id) + '=' + R.Name + ',';
            until R.Next() = 0;
        exit(Result);
    end;

    local procedure ReadAll(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        TempBlob.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line;
        end;
        // The export is UTF-16 with a byte order mark; read as text, the mark comes out as stray characters. Kept: whether the
        // declaration names UTF-16, and the text from <Root> on (line breaks dropped by ReadText).
        exit('decl=' + Format(StrPos(Result, '<?xml version="1.0" encoding="UTF-16" standalone="no"?>') > 0) + ' ' + CopyStr(Result, StrPos(Result, '<Root>')));
    end;

    [TryFunction]
    local procedure TryExportInstance(OnlyId: Integer; var Xml: Text)
    var
        Xp: XmlPort "LT Y40 XRP Export";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Xp.SetOnlyId(OnlyId);
        Xp.SetDestination(OutS);
        Xp.Export();
        Xml := ReadAll(TempBlob);
    end;

    [TryFunction]
    local procedure TryExportStatic(var Xml: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(Xmlport::"LT Y40 XRP Export", OutS);
        Xml := ReadAll(TempBlob);
    end;

    local procedure Outcome(Ok: Boolean; Xml: Text): Text
    begin
        if Ok then
            exit('ok ' + Xml);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [Test]
    procedure Y40_Export_FromCode_Instance()
    var
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Seed();
        ClearLastError();
        Observer.Observe('only2', Outcome(TryExportInstance(2, Xml), Xml));
        Observer.Observe('only2_log', Log.Take());
        Xml := '';
        Observer.Observe('all', Outcome(TryExportInstance(0, Xml), Xml));
        Observer.Observe('all_log', Log.Take());
        Observer.Expect('only2', 'ok decl=Yes <Root>  <Row>    <Id>2</Id>    <Name>n2</Name>  </Row></Root>');
        Observer.Expect('only2_log', 'init;pre only=2;row 2;post;');
        Observer.Expect('all', 'ok decl=Yes <Root>  <Row>    <Id>1</Id>    <Name>n1</Name>  </Row>  <Row>    <Id>2</Id>    <Name>n2</Name>  </Row>  <Row>    <Id>3</Id>    <Name>n3</Name>  </Row></Root>');
        Observer.Expect('all_log', 'init;pre only=0;row 1;row 2;row 3;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Y40_Export_FromCode_Static()
    var
        Xml: Text;
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Seed();
        ClearLastError();
        Observer.Observe('static', Outcome(TryExportStatic(Xml), Xml));
        Observer.Observe('log', Log.Take());
        Observer.Expect('static', 'ok decl=Yes <Root>  <Row>    <Id>1</Id>    <Name>n1</Name>  </Row>  <Row>    <Id>2</Id>    <Name>n2</Name>  </Row>  <Row>    <Id>3</Id>    <Name>n3</Name>  </Row></Root>');
        Observer.Expect('log', 'init;pre only=0;row 1;row 2;row 3;post;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryImport(Instance: Boolean; Source: Text)
    var
        Xp: XmlPort "LT Y40 XRP Import";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS);
        OutS.WriteText(Source);
        TempBlob.CreateInStream(InS);
        if Instance then begin
            Xp.SetDefaultName('dflt');
            Xp.SetSource(InS);
            Xp.Import();
        end else
            Xmlport.Import(Xmlport::"LT Y40 XRP Import", InS);
    end;

    [Test]
    procedure Y40_Import_FromCode()
    var
        R: Record "LT P128 PE Row";
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        R.DeleteAll();
        Log.Take();
        ClearLastError();
        Observer.Observe('instance', Outcome(TryImport(true, '<Root><Row><Id>7</Id></Row><Row><Id>8</Id><Name>given</Name></Row></Root>'), ''));
        Observer.Observe('instance_log', Log.Take());
        Observer.Observe('instance_rows', Rows());
        R.DeleteAll();
        Observer.Observe('static', Outcome(TryImport(false, '<Root><Row><Id>9</Id></Row></Root>'), ''));
        Observer.Observe('static_log', Log.Take());
        Observer.Observe('static_rows', Rows());
        Observer.Expect('instance', 'ok ');
        Observer.Expect('instance_log', 'pre default=dflt;insert 7 dflt;insert 8 given;');
        Observer.Expect('instance_rows', '7=dflt,8=given,');
        Observer.Expect('static', 'ok ');
        Observer.Expect('static_log', 'pre default=;insert 9 ;');
        Observer.Expect('static_rows', '9=,');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRunStatic(RequestWindow: Boolean)
    begin
        Xmlport.Run(Xmlport::"LT Y40 XRP Export", RequestWindow, false);
    end;

    [TryFunction]
    local procedure TryRunInstance(OnlyId: Integer)
    var
        Xp: XmlPort "LT Y40 XRP Export";
    begin
        Xp.SetOnlyId(OnlyId);
        Xp.Run();
    end;

    // The runs with the request window write nothing before they start: a run with a request page after
    // an uncommitted write may end in an error before the page opens (as for reports, Y36BareReportMember.al). A RequestPageHandler
    // cannot be typed on an xmlport (TestRequestPage takes a report only: must-not-compile case 2513), so the runs with the request
    // window have no handler to take the page.
    [Test]
    procedure Y40_Run_Static_NoRequestWindow()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Seed();
        ClearLastError();
        Observer.Observe('run', Outcome(TryRunStatic(false), ''));
        Observer.Observe('log', Log.Take());
        Observer.Expect('run', 'ok ');
        Observer.Expect('log', 'init;pre only=0;row 1;row 2;row 3;post;');
        Observer.Verify();
    end;

    [Test]
    procedure Y40_Run_Static_RequestWindow_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Take();
        ClearLastError();
        Observer.Observe('run', Outcome(TryRunStatic(true), ''));
        Observer.Observe('log', Log.Take());
        Observer.Expect('run', 'error:Unhandled UI: RequestPage 92728|MissingUIHandler');
        Observer.Expect('log', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Y40_Run_Instance_DefaultRequestPage_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Take();
        ClearLastError();
        Observer.Observe('run', Outcome(TryRunInstance(1), ''));
        Observer.Observe('log', Log.Take());
        Observer.Expect('run', 'error:Unhandled UI: RequestPage 92728|MissingUIHandler');
        Observer.Expect('log', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Y40_Run_Static_RequestWindow_NotInTryFunction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Log.Take();
        ClearLastError();
        asserterror Xmlport.Run(Xmlport::"LT Y40 XRP Export", true, false);
        Observer.Observe('error', GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', Log.Take());
        Observer.Expect('error', 'Unhandled UI: RequestPage 92728|MissingUIHandler');
        Observer.Expect('log', 'init;');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        R: Record "LT P128 PE Row";
    begin
        R.DeleteAll();
        Log.Reset();
        ClearLastError();
        ReceivedMessages := '';
    end;

    [Test]
    procedure XmlPort_Export_InstanceVariable_RequestPageOnInitRunsBeforeOnInitXmlPort()
    // CLAIM: Export() of an xmlport variable with a destination stream runs OnInit of the request page, then OnInitXmlPort, and not OnOpenPage.
    var
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "XPT RpInit Export";
        Stream: OutStream;
    begin
        Initialize();
        TempBlob.CreateOutStream(Stream);
        Port.SetDestination(Stream);
        Port.Export();
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'rp-init;init;pre;post;');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_Export_Static_RequestPageOnInitRunsBeforeOnInitXmlPort()
    // CLAIM: Xmlport.Export(Id, OutStream) runs OnInit of the request page, then OnInitXmlPort, and not OnOpenPage.
    var
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Stream: OutStream;
    begin
        Initialize();
        TempBlob.CreateOutStream(Stream);
        Xmlport.Export(Xmlport::"XPT RpInit Export", Stream);
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'rp-init;init;pre;post;');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_SetDestination_OnlyCallOnVariable_RequestPageOnInitHasRun()
    // CLAIM: an xmlport variable on which only SetDestination is called has run OnInit of its request page and then OnInitXmlPort.
    var
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "XPT RpInit Export";
        Stream: OutStream;
    begin
        Initialize();
        TempBlob.CreateOutStream(Stream);
        Port.SetDestination(Stream);
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'rp-init;init;');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_Run_StaticRequestWindowNoHandler_OnInitRunsOnOpenPageDoesNot()
    // CLAIM: Xmlport.Run(Id, true, false) without a handler runs OnInit of the request page and OnInitXmlPort, then raises Unhandled UI; OnOpenPage does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Xmlport.Run(Xmlport::"XPT RpInit Export", true, false);
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('log', Log.Take());
        Observer.Expect('code', 'MissingUIHandler');
        Observer.Expect('log', 'rp-init;init;');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_Run_InstanceNoHandler_OnInitRunsOnOpenPageDoesNot()
    // CLAIM: Run() of an xmlport variable without a handler runs OnInit of the request page and OnInitXmlPort, then raises Unhandled UI; OnOpenPage does not run.
    var
        Observer: Codeunit "Probe Observer";
        Port: XmlPort "XPT RpInit Export";
    begin
        Initialize();
        asserterror Port.Run();
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('log', Log.Take());
        Observer.Expect('code', 'MissingUIHandler');
        Observer.Expect('log', 'rp-init;init;');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_Run_RequestPageOnInitError_EndsBeforeOnInitXmlPortAndRequestWindow()
    // CLAIM: an Error in OnInit of the request page is the error of Xmlport.Run(Id, true, false), not Unhandled UI, and OnInitXmlPort does not run.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Xmlport.Run(Xmlport::"XPT RpInit Error", true, false);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('log', Log.Take());
        Observer.Expect('error', 'rp-init error');
        Observer.Expect('log', 'rp-init;');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_Run_NoRequestWindow_RequestPageOnInitErrorIsRaised()
    // CLAIM: Xmlport.Run(Id, false, false), which shows no request window, still runs OnInit of the request page and raises its Error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Xmlport.Run(Xmlport::"XPT RpInit Error", false, false);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('log', Log.Take());
        Observer.Expect('error', 'rp-init error');
        Observer.Expect('log', 'rp-init;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RpInitMessageHandler')]
    procedure XmlPort_Run_RequestPageOnInitMessage_ReachesHandlerBeforeUnhandledUI()
    // CLAIM: a Message in OnInit of the request page reaches the MessageHandler before Xmlport.Run raises Unhandled UI for the request window.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        asserterror Xmlport.Run(Xmlport::"XPT RpInit Message", true, false);
        Observer.Observe('message', ReceivedMessages);
        Observer.Observe('code', GetLastErrorCode());
        Observer.Observe('log', Log.Take());
        Observer.Expect('message', 'rp-init message;');
        Observer.Expect('code', 'MissingUIHandler');
        Observer.Expect('log', 'rp-init;init;');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure RpInitMessageHandler(Message: Text[1024])
    begin
        ReceivedMessages += Message + ';';
    end;
}
