// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-request-pages
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); BVR Row, BVR Log and BVR Reader of ByValueReportCallerObjects.al; BVS Caller of
//   ByValueValidateReportShapes.al; own reports 74423..74426 and codeunit 74430 "BVX Request Tests"
// local object: the by-value view when a request page trigger starts the Validate (al-runner issue 10586): on a local record, and on
//   the request page's own Rec over a stored and over a temporary SourceTable. The OnValidate of the field Code of BVR Row hands
//   Rec on by value.
// Rule pinned here: the copy has no filter, is not temporary, counts all five stored rows and holds the unsaved Code. The validated
//   record keeps its own view. BC 27.5, 28.5 and 29.0 give the same readings.
// A request page action cannot be invoked from a TestRequestPage (LTP161ActionIds.Codeunit.al), so OnAction has no cell here.

// Way: 2 OnOpenPage, 3 OnClosePage, 4 OnQueryClosePage, 5 OnValidate of a control.
report 74423 "BVX Request"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset { }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Ctl; CtlValue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        if Way = 5 then
                            ValidateLocal();
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            if Way = 2 then
                ValidateLocal();
        end;

        trigger OnClosePage()
        begin
            if Way = 3 then
                ValidateLocal();
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            if Way = 4 then
                ValidateLocal();
            exit(true);
        end;
    }

    var
        CtlValue: Text;
        Way: Integer;

    procedure Use(NewWay: Integer)
    begin
        Way := NewWay;
    end;

    local procedure ValidateLocal()
    var
        Row: Record "BVR Row";
        Caller: Codeunit "BVS Caller";
    begin
        Caller.Shape(Row);
        Row.Amount := 999;
        Row.Validate(Code, 'X');
        Caller.Done(Row);
    end;
}

// Stored SourceTable. Way: 1 OnOpenPage Rec, 2 control OnValidate Rec, 3 OnOpenPage Rec after the filters of Shape, 4 control
// OnValidate Rec after OnOpenPage set them, 5 OnAfterGetRecord Rec, 6 OnAfterGetRecord local, 8 OnAfterGetCurrRecord local,
// 9 control OnValidate local.
report 74424 "BVX Source"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset { }

    requestpage
    {
        SourceTable = "BVR Row";

        layout
        {
            area(Content)
            {
                field(Ctl; CtlValue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        if (Way = 2) or (Way = 4) then
                            ValidateRec();
                        if Way = 9 then
                            ValidateLocal();
                    end;
                }
                field(RecName; Rec.Name)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnOpenPage()
        begin
            if (Way = 3) or (Way = 4) then begin
                Rec.FilterGroup(2);
                Rec.SetFilter(Id, '>%1', 1);
                Rec.FilterGroup(0);
                Rec.SetRange(Status, Rec.Status::Open);
                Rec.Get(3);
            end;
            if (Way = 1) or (Way = 3) then
                ValidateRec();
        end;

        trigger OnAfterGetRecord()
        begin
            Seen += 1;
            if Seen > 1 then
                exit;
            if Way = 5 then
                ValidateRec();
            if Way = 6 then
                ValidateLocal();
        end;

        trigger OnAfterGetCurrRecord()
        begin
            SeenCurr += 1;
            if (Way = 8) and (SeenCurr = 1) then
                ValidateLocal();
        end;
    }

    var
        CtlValue: Text;
        Way: Integer;
        Seen: Integer;
        SeenCurr: Integer;

    procedure Use(NewWay: Integer)
    begin
        Way := NewWay;
    end;

    local procedure ValidateRec()
    var
        Reader: Codeunit "BVR Reader";
        Caller: Codeunit "BVS Caller";
    begin
        Reader.Record('caller before', Rec);
        Rec.Amount := 999;
        Rec.Validate(Code, 'X');
        Caller.Done(Rec);
    end;

    local procedure ValidateLocal()
    var
        Row: Record "BVR Row";
        Caller: Codeunit "BVS Caller";
    begin
        Caller.Shape(Row);
        Row.Amount := 999;
        Row.Validate(Code, 'X');
        Caller.Done(Row);
    end;
}

// SourceTableTemporary: OnOpenPage inserts three rows and stands on the first or the second.
// Way: 1 OnOpenPage Rec, 2 control OnValidate Rec, 5 OnAfterGetRecord Rec, 6 OnAfterGetRecord local.
report 74425 "BVX Temp Source"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset { }

    requestpage
    {
        SourceTable = "BVR Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(Ctl; CtlValue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        if Way = 2 then
                            ValidateRec();
                    end;
                }
                field(RecName; Rec.Name)
                {
                    ApplicationArea = All;
                }
            }
        }

        trigger OnOpenPage()
        var
            i: Integer;
        begin
            for i := 1 to 3 do begin
                Rec.Init();
                Rec.Id := 10 + i;
                Rec.Name := 'T';
                Rec.Insert();
            end;
            if FirstRow then
                Rec.FindFirst()
            else
                Rec.Get(12);
            if Way = 1 then
                ValidateRec();
        end;

        trigger OnAfterGetRecord()
        var
            Row: Record "BVR Row";
            Caller: Codeunit "BVS Caller";
        begin
            Seen += 1;
            if Seen > 1 then
                exit;
            if Way = 5 then
                ValidateRec();
            if Way = 6 then begin
                Caller.Shape(Row);
                Row.Amount := 999;
                Row.Validate(Code, 'X');
                Caller.Done(Row);
            end;
        end;
    }

    var
        CtlValue: Text;
        Way: Integer;
        Seen: Integer;
        FirstRow: Boolean;

    procedure Use(NewWay: Integer; NewFirstRow: Boolean)
    begin
        Way := NewWay;
        FirstRow := NewFirstRow;
    end;

    local procedure ValidateRec()
    var
        Reader: Codeunit "BVR Reader";
        Caller: Codeunit "BVS Caller";
    begin
        Reader.Record('caller before', Rec);
        Rec.Amount := 999;
        Rec.Validate(Code, 'X');
        Caller.Done(Rec);
    end;
}

// OnInit runs when the report is instantiated, before any Use() call, so BVR Log carries the switch.
report 74426 "BVX Init Request"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset { }

    requestpage
    {
        trigger OnInit()
        var
            Row: Record "BVR Row";
            Log: Codeunit "BVR Log";
            Caller: Codeunit "BVS Caller";
            Way: Integer;
            Unused: Integer;
        begin
            Log.GetStatic(Way, Unused);
            if Way <> 1 then
                exit;
            Caller.Shape(Row);
            Row.Amount := 999;
            Row.Validate(Code, 'X');
            Caller.Done(Row);
        end;
    }
}

codeunit 74430 "BVX Request Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seed()
    var
        Row: Record "BVR Row";
        Log: Codeunit "BVR Log";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 5 do begin
            Row.Init();
            Row.Id := i;
            Row.Name := CopyStr('ABCDE', i, 1);
            Row.Status := (i + 1) mod 2;
            Row.Amount := i * 10;
            Row.Insert();
        end;
        Commit();
        Log.Reset();
    end;

    // View = the filters, group, count and key of the validated record; BeforeLoaded = AreFieldsLoaded of Name and Amount before
    // the Validate. The copy is the same in every cell.
    local procedure Check(BeforeLoaded: Text; View: Text; Id: Integer)
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "BVR Log";
        Done: Text;
    begin
        Observer.Observe('caller before', Log.Take('caller before'));
        Observer.Observe('copy', Log.Take('copy'));
        Observer.Observe('copy find', Log.Take('copy find'));
        Observer.Observe('trigger rec', Log.Take('trigger rec'));
        Observer.Observe('caller after', Log.Take('caller after'));
        Done := 'loaded=true/true ' + View + ' id=' + Format(Id) + ' code=X';
        Observer.Expect('caller before', 'loaded=' + BeforeLoaded + ' ' + View + ' id=' + Format(Id) + ' code=');
        Observer.Expect('copy', 'loaded=true/true filters={} group=0 count=5 key=Id id=' + Format(Id) + ' code=X');
        Observer.Expect('copy find', 'first=1 last=5 set=5');
        Observer.Expect('trigger rec', Done);
        Observer.Expect('caller after', Done);
        Observer.Verify();
    end;

    local procedure CheckShape()
    begin
        Check('true/true', 'filters={0:Status: Open;2:Id: >1;} group=0 count=2 key=Id', 3);
    end;

    local procedure CheckAll(Id: Integer)
    begin
        Check('true/true', 'filters={} group=0 count=5 key=Id', Id);
    end;

    local procedure CheckTemporary(Id: Integer)
    begin
        Check('true/true', 'temporary filters={} group=0 count=3 key=Id', Id);
    end;

    local procedure Request(Way: Integer)
    var
        Rep: Report "BVX Request";
    begin
        Seed();
        Rep.Use(Way);
        Rep.Run();
    end;

    local procedure Source(Way: Integer)
    var
        Rep: Report "BVX Source";
    begin
        Seed();
        Rep.Use(Way);
        Rep.Run();
    end;

    local procedure TempSource(Way: Integer; FirstRow: Boolean)
    var
        Rep: Report "BVX Temp Source";
    begin
        Seed();
        Rep.Use(Way, FirstRow);
        Rep.Run();
    end;

    [RequestPageHandler]
    procedure RequestOk(var RP: TestRequestPage "BVX Request")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure RequestControl(var RP: TestRequestPage "BVX Request")
    begin
        RP.Ctl.SetValue('a');
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure SourceOk(var RP: TestRequestPage "BVX Source")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure SourceControl(var RP: TestRequestPage "BVX Source")
    begin
        RP.Ctl.SetValue('a');
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure TempOk(var RP: TestRequestPage "BVX Temp Source")
    begin
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure TempControl(var RP: TestRequestPage "BVX Temp Source")
    begin
        RP.Ctl.SetValue('a');
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure InitOk(var RP: TestRequestPage "BVX Init Request")
    begin
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('InitOk')]
    procedure BVX_OnInit_ReportRun()
    var
        Log: Codeunit "BVR Log";
    begin
        Seed();
        Log.SetStatic(1, 0);
        Report.Run(Report::"BVX Init Request");
        Log.SetStatic(0, 0);
        CheckShape();
    end;

    [Test]
    [HandlerFunctions('InitOk')]
    procedure BVX_OnInit_ReportVariable()
    var
        Log: Codeunit "BVR Log";
        Rep: Report "BVX Init Request";
    begin
        Seed();
        Log.SetStatic(1, 0);
        Rep.Run();
        Log.SetStatic(0, 0);
        CheckShape();
    end;

    [Test]
    [HandlerFunctions('RequestOk')]
    procedure BVX_Request_OnOpenPage()
    begin
        Request(2);
        CheckShape();
    end;

    [Test]
    [HandlerFunctions('RequestOk')]
    procedure BVX_Request_OnClosePage()
    begin
        Request(3);
        CheckShape();
    end;

    [Test]
    [HandlerFunctions('RequestOk')]
    procedure BVX_Request_OnQueryClosePage()
    begin
        Request(4);
        CheckShape();
    end;

    [Test]
    [HandlerFunctions('RequestControl')]
    procedure BVX_Request_ControlOnValidate()
    begin
        Request(5);
        CheckShape();
    end;

    [Test]
    [HandlerFunctions('SourceOk')]
    procedure BVX_Source_OnOpenPage_Rec()
    begin
        Source(1);
        Check('false/false', 'filters={} group=0 count=5 key=Id', 0);
    end;

    [Test]
    [HandlerFunctions('SourceControl')]
    procedure BVX_Source_Control_Rec()
    begin
        Source(2);
        CheckAll(1);
    end;

    [Test]
    [HandlerFunctions('SourceOk')]
    procedure BVX_Source_OnOpenPage_FilteredRec()
    begin
        Source(3);
        CheckShape();
    end;

    [Test]
    [HandlerFunctions('SourceControl')]
    procedure BVX_Source_Control_FilteredRec()
    begin
        Source(4);
        CheckShape();
    end;

    [Test]
    [HandlerFunctions('SourceOk')]
    procedure BVX_Source_OnAfterGetRecord_Rec()
    begin
        Source(5);
        CheckAll(1);
    end;

    [Test]
    [HandlerFunctions('SourceOk')]
    procedure BVX_Source_OnAfterGetRecord_Local()
    begin
        Source(6);
        CheckShape();
    end;

    [Test]
    [HandlerFunctions('SourceOk')]
    procedure BVX_Source_OnAfterGetCurrRecord_Local()
    begin
        Source(8);
        CheckShape();
    end;

    [Test]
    [HandlerFunctions('SourceControl')]
    procedure BVX_Source_Control_Local()
    begin
        Source(9);
        CheckShape();
    end;

    [Test]
    [HandlerFunctions('TempOk')]
    procedure BVX_TempSource_SecondRow_OnOpenPage()
    begin
        TempSource(1, false);
        CheckTemporary(12);
    end;

    [Test]
    [HandlerFunctions('TempControl')]
    procedure BVX_TempSource_SecondRow_Control()
    begin
        TempSource(2, false);
        CheckTemporary(12);
    end;

    [Test]
    [HandlerFunctions('TempOk')]
    procedure BVX_TempSource_SecondRow_OnAfterGetRecord()
    begin
        TempSource(5, false);
        CheckTemporary(12);
    end;

    [Test]
    [HandlerFunctions('TempOk')]
    procedure BVX_TempSource_SecondRow_Local()
    begin
        TempSource(6, false);
        CheckShape();
    end;

    [Test]
    [HandlerFunctions('TempOk')]
    procedure BVX_TempSource_FirstRow_OnOpenPage()
    begin
        TempSource(1, true);
        CheckTemporary(11);
    end;

    [Test]
    [HandlerFunctions('TempControl')]
    procedure BVX_TempSource_FirstRow_Control()
    begin
        TempSource(2, true);
        CheckTemporary(11);
    end;

    [Test]
    [HandlerFunctions('TempOk')]
    procedure BVX_TempSource_FirstRow_OnAfterGetRecord()
    begin
        TempSource(5, true);
        CheckTemporary(11);
    end;

    [Test]
    [HandlerFunctions('TempOk')]
    procedure BVX_TempSource_FirstRow_Local()
    begin
        TempSource(6, true);
        CheckShape();
    end;
}
