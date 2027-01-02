// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-object
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); BVR Row, BVR Log and BVR Reader of ByValueReportCallerObjects.al; own objects
//   codeunit 74394 "BVS Caller", reports 74394..74397, 74399, 74400 and reportextension 74394
// local object: report shapes for the by-value view when a report starts the Validate (al-runner issue 10586). The cells of
//   ByValueReportCaller.al use a report of one data item; the reports here have no data item, two, a nested one, a reportextension
//   without code, and start the Validate from OnInitReport or from a request page trigger. Their tests are the BVS_ procedures of
//   codeunit "BVR Tests" (ByValueReportCaller.al).
// Facts: see the Expect lines.

codeunit 74394 "BVS Caller"
{
    // The record every shape validates: a filter in group 0 and in group 2, Get(3).
    procedure Shape(var Row: Record "BVR Row")
    var
        Reader: Codeunit "BVR Reader";
    begin
        Row.FilterGroup(2);
        Row.SetFilter(Id, '>%1', 1);
        Row.FilterGroup(0);
        Row.SetRange(Status, Row.Status::Open);
        Row.Get(3);
        Reader.Record('caller before', Row);
    end;

    procedure Done(var Row: Record "BVR Row")
    var
        Reader: Codeunit "BVR Reader";
    begin
        Reader.Record('caller after', Row);
    end;

    procedure ValidateInCodeunit()
    var
        Row: Record "BVR Row";
    begin
        Shape(Row);
        Row.Validate(Code, 'X');
        Done(Row);
    end;
}

report 74394 "BVS No Item"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    dataset { }

    var
        Way: Integer;

    // 1 = OnPreReport calls a codeunit, 2 = OnPreReport calls a report procedure, 3 = OnPostReport calls a report procedure.
    procedure Use(NewWay: Integer)
    begin
        Way := NewWay;
    end;

    trigger OnPreReport()
    var
        Caller: Codeunit "BVS Caller";
    begin
        if Way = 1 then
            Caller.ValidateInCodeunit();
        if Way = 2 then
            ValidateInReport();
    end;

    trigger OnPostReport()
    begin
        if Way = 3 then
            ValidateInReport();
    end;

    local procedure ValidateInReport()
    var
        Row: Record "BVR Row";
        Caller: Codeunit "BVS Caller";
    begin
        Caller.Shape(Row);
        Row.Validate(Code, 'X');
        Caller.Done(Row);
    end;
}

report 74395 "BVS Init"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    dataset { }

    trigger OnInitReport()
    var
        Row: Record "BVR Row";
        Caller: Codeunit "BVS Caller";
    begin
        Caller.Shape(Row);
        Row.Validate(Code, 'X');
        Caller.Done(Row);
    end;
}

report 74396 "BVS Two Items"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(First; "BVR Row")
        {
            DataItemTableView = sorting(Id) where(Id = const(1));

            trigger OnAfterGetRecord()
            begin
                if Way = 1 then
                    ValidateInReport();
            end;
        }
        dataitem(Second; "BVR Row")
        {
            DataItemTableView = sorting(Id) where(Id = const(2));

            trigger OnAfterGetRecord()
            begin
                if Way = 2 then
                    ValidateInReport();
            end;
        }
    }

    var
        Way: Integer;

    // The data item whose OnAfterGetRecord validates: 1 = the first, 2 = the second.
    procedure Use(NewWay: Integer)
    begin
        Way := NewWay;
    end;

    local procedure ValidateInReport()
    var
        Row: Record "BVR Row";
        Caller: Codeunit "BVS Caller";
    begin
        Caller.Shape(Row);
        Row.Validate(Code, 'X');
        Caller.Done(Row);
    end;
}

report 74397 "BVS Nested"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Upper; "BVR Row")
        {
            DataItemTableView = sorting(Id) where(Id = const(1));

            dataitem(Lower; "BVR Row")
            {
                DataItemTableView = sorting(Id) where(Id = const(2));

                trigger OnAfterGetRecord()
                var
                    Caller: Codeunit "BVS Caller";
                begin
                    Caller.ValidateInCodeunit();
                end;
            }
        }
    }
}

report 74399 "BVS Extended"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    dataset { }

    trigger OnPreReport()
    var
        Caller: Codeunit "BVS Caller";
    begin
        Caller.ValidateInCodeunit();
    end;
}

reportextension 74394 "BVS Extension" extends "BVS Extended"
{
}

report 74400 "BVS Request"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset { }

    requestpage
    {
        trigger OnOpenPage()
        var
            Row: Record "BVR Row";
            Caller: Codeunit "BVS Caller";
        begin
            Caller.Shape(Row);
            Row.Validate(Code, 'X');
            Caller.Done(Row);
        end;
    }
}
