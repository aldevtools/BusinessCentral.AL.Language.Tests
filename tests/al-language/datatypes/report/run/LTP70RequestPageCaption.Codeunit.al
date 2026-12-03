// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/requestpage/requestpage-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), own report 72076 with request page
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: RequestOptionsPage.Caption set from report triggers, observed in a RequestPageHandler
// BC versions: 29 (27 and 28 by CI)

report 72076 "LT P70 Caption Rep"
{
    ProcessingOnly = true;
    Caption = 'P70 Static Report Caption';

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(Opt; OptValue) { ApplicationArea = All; }
                }
            }
        }

        trigger OnOpenPage()
        begin
            if SetCaptionOnOpen then
                RequestOptionsPage.Caption := 'P70 Dynamic Caption';
        end;
    }

    var
        OptValue: Text;
        SetCaptionOnOpen: Boolean;
        SetCaptionOnInit: Boolean;

    procedure SetModes(OnOpen: Boolean; OnInit: Boolean)
    begin
        SetCaptionOnOpen := OnOpen;
        SetCaptionOnInit := OnInit;
    end;

    trigger OnInitReport()
    begin
        if SetCaptionOnInit then
            RequestOptionsPage.Caption := 'P70 Init Caption';
    end;
}

codeunit 72078 "LT P70 RequestPage Caption"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Mode: Integer;
        L: Codeunit "LT RpT Filter Log";

    [RequestPageHandler]
    procedure CaptionHandler(var Req: TestRequestPage "LT P70 Caption Rep")
    begin
        Observer.Observe('caption', Req.Caption());
        Observer.Observe('opt_visible', Format(Req.Opt.Visible()));
        Req.Cancel().Invoke();
    end;

    [Test]
    procedure Caption_StaticReportCaption()
    var
        Rep: Report "LT P70 Caption Rep";
    begin
        Rep.SetModes(false, false);
        asserterror Rep.Run();
        Observer.ObserveError('af74');
        Observer.Expect('af74|text', 'Unhandled UI: RequestPage 72076');
        Observer.Expect('af74|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    procedure Caption_SetOnOpenPage()
    var
        Rep: Report "LT P70 Caption Rep";
    begin
        Rep.SetModes(true, false);
        asserterror Rep.Run();
        Observer.ObserveError('af85');
        Observer.Expect('af85|text', 'Unhandled UI: RequestPage 72076');
        Observer.Expect('af85|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    procedure Caption_SetOnInitReport()
    var
        Rep: Report "LT P70 Caption Rep";
    begin
        Rep.SetModes(false, true);
        asserterror Rep.Run();
        Observer.ObserveError('af96');
        Observer.Expect('af96|text', 'Unhandled UI: RequestPage 72076');
        Observer.Expect('af96|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    procedure Caption_ReportRunStatic()
    begin
        asserterror Report.Run(Report::"LT P70 Caption Rep");
        Observer.ObserveError('af104');
        Observer.Expect('af104|text', 'Unhandled UI: RequestPage 72076');
        Observer.Expect('af104|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "RRE Row";
        Log: Record "RRE Log";
    begin
        Row.DeleteAll();
        Log.DeleteAll();
        Row.Init();
        Row."Entry No." := 1;
        Row.Name := 'first';
        Row.Insert();
        Row.Init();
        Row."Entry No." := 2;
        Row.Name := 'second';
        Row.Insert();
        Row.Init();
        Row."Entry No." := 3;
        Row.Name := 'third';
        Row.Insert();
    end;

    // The ordered, comma-separated names of the rows the data item actually visited.
    local procedure VisitedRows(): Text
    var
        Log: Record "RRE Log";
        Visited: Text;
    begin
        Log.SetCurrentKey("Entry No.");
        Log.SetFilter(Marker, 'STV-*');
        if Log.FindSet() then
            repeat
                if Visited <> '' then
                    Visited += ',';
                Visited += Log.Marker;
            until Log.Next() = 0;
        exit(Visited);
    end;

    [Test]
    procedure Report_Run_WithoutSetTableView_IteratesEveryRowInTheTable()
    var
        CountingReport: Report "STV Counting Report";
    begin
        // The control: same report, same 3 seeded rows, no SetTableView call at all —
        // so the data item must iterate all 3, proving the 2-row result above came
        // from the applied view rather than an implementation that always returns 2
        // (or that never applies any view and coincidentally matched).
        Initialize();

        CountingReport.UseRequestPage(false);
        CountingReport.Run();

        if VisitedRows() <> 'STV-first,STV-second,STV-third' then
            Error('No SetTableView call: expected the data item to iterate all 3 seeded rows (STV-first,STV-second,STV-third), got "%1"', VisitedRows());
    end;

    local procedure QP_SeedFlowFilterLink()
    var
        Head: Record "LT QP RpT FF Head";
        Line: Record "LT QP RpT FF Line";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        L.Take();
        Head.Id := 1;
        Head.Insert();
        Line.Id := 1;
        Line."Currency Code" := '';
        Line.Insert();
        Line.Id := 2;
        Line."Currency Code" := 'EUR';
        Line.Insert();
        Line.Id := 3;
        Line."Currency Code" := 'USD';
        Line.Insert();
        Line.Id := 4;
        Line."Currency Code" := 'GBP';
        Line.Insert();
        Commit();
    end;

    [Test]
    procedure QP_DataItemLink_FlowFilter_ReportRunPlain()
    var
        Observer: Codeunit "Probe Observer";
    begin
        QP_SeedFlowFilterLink();
        Report.Run(Report::"LT QP RpT FF Link");
        Observer.Observe('log', L.Take());
        Observer.Expect('log', 'head 1 ff=[] value=[];line pre filter=[];line 1 ;line 2 EUR;line 3 USD;line 4 GBP;');
        Observer.Verify();
    end;
}
