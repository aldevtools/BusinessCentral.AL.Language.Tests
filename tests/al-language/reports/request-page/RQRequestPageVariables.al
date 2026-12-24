// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-request-pages
// Scope: in-scope
// Fixtures used: SH Trace (codeunit 53001); own objects 94620 - 94626
// Probe (al-runner issue 11500): which variable a control of a report's request page binds. A variable of the request page beside a
//   variable of the report with the same name (the report's own control, and a control a reportextension adds), a protected request page
//   variable, a field of the request page's source table beside a variable of the same name, and variable controls on a temporary source
//   table with no row and with one row.
// BC versions: 27, 28, 29

table 94620 "LT RQ Row"
{
    fields
    {
        field(1; Id; Code[10]) { }
        field(2; Name; Text[50]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

report 94621 "LT RQ Own"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(F; Both)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Both: Text;

        trigger OnOpenPage()
        begin
            Both := 'page';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('close page=' + Both);
        end;
    }

    trigger OnInitReport()
    begin
        Both := 'report';
    end;

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('prereport report=' + Both);
    end;

    var
        Both: Text;
}

report 94622 "LT RQ Base"
{
    ProcessingOnly = true;

    requestpage
    {
        layout
        {
            area(Content) { }
        }

        var
            Hidden: Text;

        protected var
            PageOnly: Text;
            Shared: Text;

        trigger OnOpenPage()
        begin
            Hidden := 'pageHidden';
            PageOnly := 'pageOnly';
            Shared := 'pageShared';
        end;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('close hidden=' + Hidden + ' only=' + PageOnly + ' shared=' + Shared);
        end;
    }

    trigger OnInitReport()
    begin
        Hidden := 'reportHidden';
        Shared := 'reportShared';
    end;

    trigger OnPreReport()
    var
        Trace: Codeunit "SH Trace";
    begin
        Trace.Add('prereport hidden=' + Hidden + ' shared=' + Shared);
    end;

    protected var
        Hidden: Text;
        Shared: Text;
}

reportextension 94623 "LT RQ Base Ext" extends "LT RQ Base"
{
    requestpage
    {
        layout
        {
            addlast(Content)
            {
                field(FHidden; Hidden)
                {
                    ApplicationArea = All;
                }
                field(FOnly; PageOnly)
                {
                    ApplicationArea = All;
                }
                field(FShared; Shared)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}

report 94624 "LT RQ Field"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQ Row";

        layout
        {
            area(Content)
            {
                field(F; Name)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            Name: Text;

        trigger OnClosePage()
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('close rec=' + Rec.Name);
        end;
    }
}

report 94625 "LT RQ No Row"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQ Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(Other; OtherText)
                {
                    ApplicationArea = All;
                }
                field(Task; ScheduleTask)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            OtherText: Text;
            ScheduleTask: Boolean;

        trigger OnOpenPage()
        begin
            OtherText := 'o0';
            ScheduleTask := true;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        var
            Trace: Codeunit "SH Trace";
        begin
            Trace.Add('query other=' + OtherText + ' task=' + Format(ScheduleTask, 0, 9));
            exit(true);
        end;
    }
}

report 94626 "LT RQ One Row"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQ Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(Other; OtherText)
                {
                    ApplicationArea = All;
                }
                field(Task; ScheduleTask)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            OtherText: Text;
            ScheduleTask: Boolean;

        trigger OnOpenPage()
        begin
            Rec.Id := 'A';
            Rec.Insert();
            OtherText := 'o0';
            ScheduleTask := true;
        end;
    }
}

codeunit 94620 "LT RQ ReqPage Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Trace: Codeunit "SH Trace";

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure OwnControlBindsTheRequestPageVariable()
    begin
        Trace.Reset();
        Report.Run(Report::"LT RQ Own");
        AssertTrace('F=page;close page=set;prereport report=report;');
    end;

    [RequestPageHandler]
    procedure OwnHandler(var Page: TestRequestPage "LT RQ Own")
    begin
        Trace.Add('F=' + Page.F.Value());
        Page.F.SetValue('set');
        Page.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ExtHandler')]
    procedure ExtensionControlSeesProtectedRequestPageVariablesOnly()
    begin
        Trace.Reset();
        Report.Run(Report::"LT RQ Base");
        AssertTrace('hidden=reportHidden only=pageOnly shared=pageShared;' +
            'close hidden=pageHidden only=setOnly shared=setShared;' +
            'prereport hidden=setHidden shared=reportShared;');
    end;

    [RequestPageHandler]
    procedure ExtHandler(var Page: TestRequestPage "LT RQ Base")
    begin
        Trace.Add('hidden=' + Page.FHidden.Value() + ' only=' + Page.FOnly.Value() + ' shared=' + Page.FShared.Value());
        Page.FHidden.SetValue('setHidden');
        Page.FOnly.SetValue('setOnly');
        Page.FShared.SetValue('setShared');
        Page.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('FieldHandler')]
    procedure SourceTableFieldWinsOverAVariableOfTheSameName()
    var
        Row: Record "LT RQ Row";
    begin
        Trace.Reset();
        Row.DeleteAll();
        Row.Id := 'K';
        Row.Name := 'field';
        Row.Insert();
        Commit();
        Report.Run(Report::"LT RQ Field");
        Row.Get('K');
        Trace.Add('table=' + Row.Name);
        Row.Delete();
        Commit();
        AssertTrace('F=field;close rec=set;table=set;');
    end;

    [RequestPageHandler]
    procedure FieldHandler(var Page: TestRequestPage "LT RQ Field")
    begin
        Trace.Add('F=' + Page.F.Value());
        Page.F.SetValue('set');
        Page.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('NoRowHandler')]
    procedure VariableControlsReadBlankOnAnEmptyTemporarySourceTable()
    begin
        Trace.Reset();
        Report.Run(Report::"LT RQ No Row");
        AssertTrace('other= task=;query other=o0 task=true;');
    end;

    [RequestPageHandler]
    procedure NoRowHandler(var Page: TestRequestPage "LT RQ No Row")
    begin
        Trace.Add('other=' + Page.Other.Value() + ' task=' + Page.Task.Value());
        Page.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('NoRowSetHandler')]
    procedure SettingAVariableControlOnAnEmptyTemporarySourceTableWritesTheVariable()
    begin
        Trace.Reset();
        Report.Run(Report::"LT RQ No Row");
        AssertTrace('task=No;query other=o0 task=false;');
    end;

    [RequestPageHandler]
    procedure NoRowSetHandler(var Page: TestRequestPage "LT RQ No Row")
    begin
        Page.Task.SetValue(false);
        Trace.Add('task=' + Page.Task.Value());
        Page.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OneRowHandler')]
    procedure VariableControlsShowTheirValuesOnATemporarySourceTableWithARow()
    begin
        Trace.Reset();
        Report.Run(Report::"LT RQ One Row");
        AssertTrace('other=o0 task=Yes;');
    end;

    [RequestPageHandler]
    procedure OneRowHandler(var Page: TestRequestPage "LT RQ One Row")
    begin
        Trace.Add('other=' + Page.Other.Value() + ' task=' + Page.Task.Value());
        Page.OK().Invoke();
    end;

    local procedure AssertTrace(Expected: Text)
    var
        Actual: Text;
    begin
        Actual := Trace.Joined();
        if Actual <> Expected then
            Error('expected <%1>, got <%2>', Expected, Actual);
    end;
}
