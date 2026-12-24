// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-request-pages
// Scope: in-scope
// Fixtures used: SH Trace (codeunit 53001); own objects 94620 - 94629
// Probe (al-runner issue 11500): which variable a control of a report's request page binds. A variable of the request page beside a
//   variable of the report with the same name (the report's own control, and a control a reportextension adds), a protected request page
//   variable, a field of the request page's source table beside a variable of the same name, and variable controls on a temporary source
//   table with no row and with one row, and controls of every type, over a report variable and on a source table that is not temporary.
// BC versions: 27, 28, 29

table 94620 "LT RQV Row"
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
        SourceTable = "LT RQV Row";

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
        SourceTable = "LT RQV Row";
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
        SourceTable = "LT RQV Row";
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

enum 94629 "LT RQ Kind"
{
    value(0; One) { }
    value(1; Two) { }
}

table 94628 "LT RQ Empty Row"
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

report 94627 "LT RQ Types"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQV Row";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(FI; IV)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        TxV := 'validated';
                    end;
                }
                field(FD; DV)
                {
                    ApplicationArea = All;
                }
                field(FDa; DaV)
                {
                    ApplicationArea = All;
                }
                field(FC; CV)
                {
                    ApplicationArea = All;
                }
                field(FOp; OpV)
                {
                    ApplicationArea = All;
                }
                field(FEn; EnV)
                {
                    ApplicationArea = All;
                }
                field(FTm; TmV)
                {
                    ApplicationArea = All;
                }
                field(FTx; TxV)
                {
                    ApplicationArea = All;
                }
                field(FBo; BoV)
                {
                    ApplicationArea = All;
                }
                field(FArr; Arr[2])
                {
                    ApplicationArea = All;
                }
                field(FExpr; IV + 1)
                {
                    ApplicationArea = All;
                }
                field(FRw; Rw.Name)
                {
                    ApplicationArea = All;
                }
                field(FRec; Rec.Name)
                {
                    ApplicationArea = All;
                }
                field(FGlobal; GlobalText)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            IV: Integer;
            DV: Decimal;
            DaV: Date;
            CV: Code[10];
            OpV: Option A,B,C;
            EnV: Enum "LT RQ Kind";
            TmV: Time;
            TxV: Text;
            BoV: Boolean;
            Arr: array[2] of Integer;
            Rw: Record "LT RQV Row";

        trigger OnOpenPage()
        begin
            IV := 5;
            DV := 1.5;
            DaV := 20260105D;
            CV := 'c1';
            OpV := 1;
            EnV := Enum::"LT RQ Kind"::Two;
            TmV := 123000T;
            TxV := 'o0';
            BoV := true;
            Arr[2] := 7;
            Rw.Name := 'rw1';
            GlobalText := 'g0';
        end;
    }

    var
        GlobalText: Text;
}

report 94628 "LT RQ Stored Empty"
{
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT RQ Empty Row";

        layout
        {
            area(Content)
            {
                field(Other; OtherText)
                {
                    ApplicationArea = All;
                }
            }
        }

        var
            OtherText: Text;

        trigger OnOpenPage()
        begin
            OtherText := 'o0';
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
        Row: Record "LT RQV Row";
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

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure EveryVariableControlReadsBlankWithoutARowUntilOneIsSet()
    begin
        Trace.Reset();
        Report.Run(Report::"LT RQ Types");
        AssertTrace('FI=;FD=;FDa=;FC=;FOp=;FEn=;FTm=;FTx=;FBo=;FArr=;FExpr=;FRw=;FRec=;FGlobal=;FI=9;FD=1.50;FDa=1/5/2026;FC=C1;FOp=B;FEn=Two;FTm=12:30:00 PM;FTx=validated;FBo=Yes;FArr=7;FExpr=10;FRw=rw1;FRec=;FGlobal=g0;');
    end;

    [RequestPageHandler]
    procedure TypesHandler(var Page: TestRequestPage "LT RQ Types")
    begin
        ReadAll(Page);
        Page.FI.SetValue(9);
        ReadAll(Page);
        Page.OK().Invoke();
    end;

    local procedure ReadAll(var Page: TestRequestPage "LT RQ Types")
    begin
        Trace.Add('FI=' + Page.FI.Value());
        Trace.Add('FD=' + Page.FD.Value());
        Trace.Add('FDa=' + Page.FDa.Value());
        Trace.Add('FC=' + Page.FC.Value());
        Trace.Add('FOp=' + Page.FOp.Value());
        Trace.Add('FEn=' + Page.FEn.Value());
        Trace.Add('FTm=' + Page.FTm.Value());
        Trace.Add('FTx=' + Page.FTx.Value());
        Trace.Add('FBo=' + Page.FBo.Value());
        Trace.Add('FArr=' + Page.FArr.Value());
        Trace.Add('FExpr=' + Page.FExpr.Value());
        Trace.Add('FRw=' + Page.FRw.Value());
        Trace.Add('FRec=' + Page.FRec.Value());
        Trace.Add('FGlobal=' + Page.FGlobal.Value());
    end;

    [Test]
    [HandlerFunctions('StoredEmptyHandler')]
    procedure VariableControlReadsBlankOnAnEmptySourceTableThatIsNotTemporary()
    begin
        Trace.Reset();
        Report.Run(Report::"LT RQ Stored Empty");
        AssertTrace('other=;');
    end;

    [RequestPageHandler]
    procedure StoredEmptyHandler(var Page: TestRequestPage "LT RQ Stored Empty")
    begin
        Trace.Add('other=' + Page.Other.Value());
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
