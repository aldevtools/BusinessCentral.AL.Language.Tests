// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 93020 - 93054; SH Trace (codeunit 53001)
// Probe (corpus PR 1937 review round 1; runner PR 10269 review round 3, H1 and H2; al-runner issue 6924): neighbors of
//   ReportExtRequestPageMixedMirror.al. Two report extensions each put a request page control on the same protected Text[30] variable of
//   the base report that no base control shows; one or both have a request page section only.
//   - E: the higher id has OnPreReport, the lower id a request page section only (A of the sibling file); F: the higher id has a
//     request page section only, the lower id OnPreReport (B). In E and F the higher id is DECLARED FIRST in the file and adds its
//     control with addfirst, so it is first on the page. Cells: set the higher-id control, set the lower-id control; Report.Run and
//     Report.RunRequestPage.
//   - NA1 to NC2: shapes A, B, C with the lower-id control (1) or the higher-id control (2) NAMED LIKE THE VARIABLE, field(SharedText;
//     SharedText). Cells: RunRequestPage with a parameters text that seeds SharedText; Report.Execute with that text; Report.Run setting
//     the higher-id control, then the lower-id control.
//   - SA, SB, SC: shapes A, B, C on a SaveValues = true base page. One sequence per shape: set the lower-id control and close with OK; next
//     run Cancel; next run OK; set the higher-id control and close with OK; next run Cancel; then RunRequestPage with no parameters text.
// Facts (local BC 27.5, 28.5 and 29.0, same values on all three):
//   - E and F: the lower-id control writes and the higher-id control does not, as in A and B. Declaration order and addfirst do not
//     change the winner.
//   - A control named like the variable changes nothing: seeding by the variable name fills both controls (RunRequestPage) and reaches
//     OnPreReport of the base and of the run-changing extension (Execute); the parameters text lists <Field name="SharedText">seed</Field>
//     once. The lower-id control writes and the higher-id control does not, whichever of them has the variable's name.
//   - SaveValues, OK close, in A, B and C: the lower-id value is saved; the next run opens with it in both controls and OnPreReport sees
//     it. A later SetValue on the higher-id control with an OK close saves nothing new: the run sees the saved value and the next run
//     still opens with it. RunRequestPage with no parameters text opens with the defaults (empty) and returns <Field name="SharedText" />.
// Not measured: extensions from different apps; a run change through a dataset or rendering section only; seeding by a control name
//   when the other control has the variable's name; SaveValues in shapes D, E and F; other value types than Text[30] in these shapes.
// BC versions: 27, 28, 29

// E (A reversed): the higher id (93024) is declared first, its control added with addfirst, and has OnPreReport; the lower id (93023) has a request page section only.
report 93022 "RXY E Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(One; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Opts)
                {
                    field(BaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                }
            }
        }
    }

    protected var
        BaseVal: Integer;
        SharedText: Text[30];

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText);
    end;
}

reportextension 93024 "RXY E Hi Run" extends "RXY E Base"
{
    requestpage
    {
        layout
        {
            addfirst(Opts)
            {
                field(HiCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'HiCtl';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('hi 93024 PreReport text=' + SharedText);
    end;
}

reportextension 93023 "RXY E Lo Plain" extends "RXY E Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(LoCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'LoCtl';
                }
            }
        }
    }
}


// F (B reversed): the higher id (93027) is declared first, its control added with addfirst, request page section only; the lower id (93026) has OnPreReport.
report 93025 "RXY F Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(One; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Opts)
                {
                    field(BaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                }
            }
        }
    }

    protected var
        BaseVal: Integer;
        SharedText: Text[30];

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText);
    end;
}

reportextension 93027 "RXY F Hi Plain" extends "RXY F Base"
{
    requestpage
    {
        layout
        {
            addfirst(Opts)
            {
                field(HiCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'HiCtl';
                }
            }
        }
    }
}

reportextension 93026 "RXY F Lo Run" extends "RXY F Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(LoCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'LoCtl';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('lo 93026 PreReport text=' + SharedText);
    end;
}


// NA1 (shape A: lower id request page only, higher id OnPreReport): the lower-id control (93029) is named like the variable, SharedText.
report 93028 "RXY NA1 Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(One; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Opts)
                {
                    field(BaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                }
            }
        }
    }

    protected var
        BaseVal: Integer;
        SharedText: Text[30];

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText);
    end;
}

reportextension 93029 "RXY NA1 Lo Plain" extends "RXY NA1 Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(SharedText; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'SharedText';
                }
            }
        }
    }
}

reportextension 93030 "RXY NA1 Hi Run" extends "RXY NA1 Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(HiCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'HiCtl';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('hi 93030 PreReport text=' + SharedText);
    end;
}


// NA2 (shape A: lower id request page only, higher id OnPreReport): the higher-id control (93033) is named like the variable, SharedText.
report 93031 "RXY NA2 Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(One; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Opts)
                {
                    field(BaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                }
            }
        }
    }

    protected var
        BaseVal: Integer;
        SharedText: Text[30];

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText);
    end;
}

reportextension 93032 "RXY NA2 Lo Plain" extends "RXY NA2 Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(LoCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'LoCtl';
                }
            }
        }
    }
}

reportextension 93033 "RXY NA2 Hi Run" extends "RXY NA2 Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(SharedText; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'SharedText';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('hi 93033 PreReport text=' + SharedText);
    end;
}


// NB1 (shape B: lower id OnPreReport, higher id request page only): the lower-id control (93035) is named like the variable, SharedText.
report 93034 "RXY NB1 Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(One; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Opts)
                {
                    field(BaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                }
            }
        }
    }

    protected var
        BaseVal: Integer;
        SharedText: Text[30];

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText);
    end;
}

reportextension 93035 "RXY NB1 Lo Run" extends "RXY NB1 Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(SharedText; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'SharedText';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('lo 93035 PreReport text=' + SharedText);
    end;
}

reportextension 93036 "RXY NB1 Hi Plain" extends "RXY NB1 Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(HiCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'HiCtl';
                }
            }
        }
    }
}


// NB2 (shape B: lower id OnPreReport, higher id request page only): the higher-id control (93039) is named like the variable, SharedText.
report 93037 "RXY NB2 Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(One; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Opts)
                {
                    field(BaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                }
            }
        }
    }

    protected var
        BaseVal: Integer;
        SharedText: Text[30];

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText);
    end;
}

reportextension 93038 "RXY NB2 Lo Run" extends "RXY NB2 Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(LoCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'LoCtl';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('lo 93038 PreReport text=' + SharedText);
    end;
}

reportextension 93039 "RXY NB2 Hi Plain" extends "RXY NB2 Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(SharedText; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'SharedText';
                }
            }
        }
    }
}


// NC1 (shape C: both request page only): the lower-id control (93041) is named like the variable, SharedText.
report 93040 "RXY NC1 Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(One; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Opts)
                {
                    field(BaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                }
            }
        }
    }

    protected var
        BaseVal: Integer;
        SharedText: Text[30];

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText);
    end;
}

reportextension 93041 "RXY NC1 Lo Plain" extends "RXY NC1 Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(SharedText; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'SharedText';
                }
            }
        }
    }
}

reportextension 93042 "RXY NC1 Hi Plain" extends "RXY NC1 Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(HiCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'HiCtl';
                }
            }
        }
    }
}


// NC2 (shape C: both request page only): the higher-id control (93045) is named like the variable, SharedText.
report 93043 "RXY NC2 Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(One; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Opts)
                {
                    field(BaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                }
            }
        }
    }

    protected var
        BaseVal: Integer;
        SharedText: Text[30];

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText);
    end;
}

reportextension 93044 "RXY NC2 Lo Plain" extends "RXY NC2 Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(LoCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'LoCtl';
                }
            }
        }
    }
}

reportextension 93045 "RXY NC2 Hi Plain" extends "RXY NC2 Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(SharedText; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'SharedText';
                }
            }
        }
    }
}


// SA (shape A on a SaveValues = true base page: lower id request page only, higher id OnPreReport).
report 93046 "RXY SA Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(One; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Opts)
                {
                    field(BaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                }
            }
        }
    }

    protected var
        BaseVal: Integer;
        SharedText: Text[30];

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText);
    end;
}

reportextension 93047 "RXY SA Lo Plain" extends "RXY SA Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(LoCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'LoCtl';
                }
            }
        }
    }
}

reportextension 93048 "RXY SA Hi Run" extends "RXY SA Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(HiCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'HiCtl';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('hi 93048 PreReport text=' + SharedText);
    end;
}


// SB (shape B on a SaveValues = true base page: lower id OnPreReport, higher id request page only).
report 93049 "RXY SB Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(One; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Opts)
                {
                    field(BaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                }
            }
        }
    }

    protected var
        BaseVal: Integer;
        SharedText: Text[30];

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText);
    end;
}

reportextension 93050 "RXY SB Lo Run" extends "RXY SB Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(LoCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'LoCtl';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('lo 93050 PreReport text=' + SharedText);
    end;
}

reportextension 93051 "RXY SB Hi Plain" extends "RXY SB Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(HiCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'HiCtl';
                }
            }
        }
    }
}


// SC (shape C on a SaveValues = true base page: both request page only).
report 93052 "RXY SC Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(One; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Opts)
                {
                    field(BaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                }
            }
        }
    }

    protected var
        BaseVal: Integer;
        SharedText: Text[30];

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText);
    end;
}

reportextension 93053 "RXY SC Lo Plain" extends "RXY SC Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(LoCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'LoCtl';
                }
            }
        }
    }
}

reportextension 93054 "RXY SC Hi Plain" extends "RXY SC Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(HiCtl; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'HiCtl';
                }
            }
        }
    }
}

codeunit 93021 "RXY Mixed Mirror More Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SH Trace";
        Step: Integer;

    local procedure Start()
    begin
        Log.Take();
    end;

    local procedure Options(Parameters: Text): Text
    var
        StartAt: Integer;
        EndAt: Integer;
    begin
        StartAt := Parameters.IndexOf('<Options>');
        EndAt := Parameters.IndexOf('</Options>');
        if (StartAt = 0) or (EndAt = 0) then
            exit('<no options: ' + CopyStr(Parameters, 1, 200) + '>');
        exit(CopyStr(Parameters, StartAt + 9, EndAt - StartAt - 9));
    end;

    local procedure Seeded(Name: Text; Id: Integer; Fields: Text): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters name="' + Name + '" id="' + Format(Id) + '"><Options>' + Fields +
            '</Options><DataItems></DataItems></ReportParameters>');
    end;

    // ---- E (A reversed): the higher id (93024) is declared first, its control added with addfirst, and has OnPreReport; the lower id (93023) has a request page section only. ----

    local procedure EControls(var RP: TestRequestPage "RXY E Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    // Step 1: set the higher-id control. Step 2: set the lower-id control. Step 0: read only. Then OK.
    [RequestPageHandler]
    procedure EHandler(var RP: TestRequestPage "RXY E Base")
    begin
        EControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    EControls(RP, 'hictl set');
                end;
            2:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    EControls(RP, 'loctl set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('EHandler')]
    procedure E_Run_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXY E Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];base PreReport text=;hi 93024 PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('EHandler')]
    procedure E_Run_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXY E Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;hi 93024 PreReport text=vloctl;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('EHandler')]
    procedure E_RunRequestPage_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXY E Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('EHandler')]
    procedure E_RunRequestPage_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXY E Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vloctl</Field>');
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];');
        Observer.Verify();
    end;

    // ---- F (B reversed): the higher id (93027) is declared first, its control added with addfirst, request page section only; the lower id (93026) has OnPreReport. ----

    local procedure FControls(var RP: TestRequestPage "RXY F Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    // Step 1: set the higher-id control. Step 2: set the lower-id control. Step 0: read only. Then OK.
    [RequestPageHandler]
    procedure FHandler(var RP: TestRequestPage "RXY F Base")
    begin
        FControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    FControls(RP, 'hictl set');
                end;
            2:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    FControls(RP, 'loctl set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('FHandler')]
    procedure F_Run_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXY F Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];base PreReport text=;lo 93026 PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FHandler')]
    procedure F_Run_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXY F Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;lo 93026 PreReport text=vloctl;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FHandler')]
    procedure F_RunRequestPage_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXY F Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('FHandler')]
    procedure F_RunRequestPage_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXY F Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vloctl</Field>');
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];');
        Observer.Verify();
    end;

    // ---- NA1 (shape A: lower id request page only, higher id OnPreReport): the lower-id control (93029) is named like the variable, SharedText. ----

    local procedure NA1Controls(var RP: TestRequestPage "RXY NA1 Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.SharedText.Value() + ']');
    end;

    // Step 1: set the higher-id control. Step 2: set the lower-id control. Step 0: read only. Then OK.
    [RequestPageHandler]
    procedure NA1Handler(var RP: TestRequestPage "RXY NA1 Base")
    begin
        NA1Controls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    NA1Controls(RP, 'hictl set');
                end;
            2:
                begin
                    RP.SharedText.SetValue('vloctl');
                    NA1Controls(RP, 'loctl set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('NA1Handler')]
    procedure NA1_RunRequestPage_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXY NA1 Base",
            Seeded('RXY NA1 Base', Report::"RXY NA1 Base", '<Field name="SharedText">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">seed</Field>');
        Observer.Expect('log', 'open: hictl=[seed] loctl=[seed];');
        Observer.Verify();
    end;

    [Test]
    procedure NA1_Execute_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Report.Execute(Report::"RXY NA1 Base", Seeded('RXY NA1 Base', Report::"RXY NA1 Base", '<Field name="SharedText">seed</Field>'));
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'base PreReport text=seed;hi 93030 PreReport text=seed;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NA1Handler')]
    procedure NA1_Run_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXY NA1 Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];base PreReport text=;hi 93030 PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NA1Handler')]
    procedure NA1_Run_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXY NA1 Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;hi 93030 PreReport text=vloctl;');
        Observer.Verify();
    end;

    // ---- NA2 (shape A: lower id request page only, higher id OnPreReport): the higher-id control (93033) is named like the variable, SharedText. ----

    local procedure NA2Controls(var RP: TestRequestPage "RXY NA2 Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.SharedText.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    // Step 1: set the higher-id control. Step 2: set the lower-id control. Step 0: read only. Then OK.
    [RequestPageHandler]
    procedure NA2Handler(var RP: TestRequestPage "RXY NA2 Base")
    begin
        NA2Controls(RP, 'open');
        case Step of
            1:
                begin
                    RP.SharedText.SetValue('vhictl');
                    NA2Controls(RP, 'hictl set');
                end;
            2:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    NA2Controls(RP, 'loctl set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('NA2Handler')]
    procedure NA2_RunRequestPage_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXY NA2 Base",
            Seeded('RXY NA2 Base', Report::"RXY NA2 Base", '<Field name="SharedText">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">seed</Field>');
        Observer.Expect('log', 'open: hictl=[seed] loctl=[seed];');
        Observer.Verify();
    end;

    [Test]
    procedure NA2_Execute_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Report.Execute(Report::"RXY NA2 Base", Seeded('RXY NA2 Base', Report::"RXY NA2 Base", '<Field name="SharedText">seed</Field>'));
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'base PreReport text=seed;hi 93033 PreReport text=seed;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NA2Handler')]
    procedure NA2_Run_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXY NA2 Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];base PreReport text=;hi 93033 PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NA2Handler')]
    procedure NA2_Run_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXY NA2 Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;hi 93033 PreReport text=vloctl;');
        Observer.Verify();
    end;

    // ---- NB1 (shape B: lower id OnPreReport, higher id request page only): the lower-id control (93035) is named like the variable, SharedText. ----

    local procedure NB1Controls(var RP: TestRequestPage "RXY NB1 Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.SharedText.Value() + ']');
    end;

    // Step 1: set the higher-id control. Step 2: set the lower-id control. Step 0: read only. Then OK.
    [RequestPageHandler]
    procedure NB1Handler(var RP: TestRequestPage "RXY NB1 Base")
    begin
        NB1Controls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    NB1Controls(RP, 'hictl set');
                end;
            2:
                begin
                    RP.SharedText.SetValue('vloctl');
                    NB1Controls(RP, 'loctl set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('NB1Handler')]
    procedure NB1_RunRequestPage_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXY NB1 Base",
            Seeded('RXY NB1 Base', Report::"RXY NB1 Base", '<Field name="SharedText">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">seed</Field>');
        Observer.Expect('log', 'open: hictl=[seed] loctl=[seed];');
        Observer.Verify();
    end;

    [Test]
    procedure NB1_Execute_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Report.Execute(Report::"RXY NB1 Base", Seeded('RXY NB1 Base', Report::"RXY NB1 Base", '<Field name="SharedText">seed</Field>'));
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'base PreReport text=seed;lo 93035 PreReport text=seed;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NB1Handler')]
    procedure NB1_Run_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXY NB1 Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];base PreReport text=;lo 93035 PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NB1Handler')]
    procedure NB1_Run_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXY NB1 Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;lo 93035 PreReport text=vloctl;');
        Observer.Verify();
    end;

    // ---- NB2 (shape B: lower id OnPreReport, higher id request page only): the higher-id control (93039) is named like the variable, SharedText. ----

    local procedure NB2Controls(var RP: TestRequestPage "RXY NB2 Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.SharedText.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    // Step 1: set the higher-id control. Step 2: set the lower-id control. Step 0: read only. Then OK.
    [RequestPageHandler]
    procedure NB2Handler(var RP: TestRequestPage "RXY NB2 Base")
    begin
        NB2Controls(RP, 'open');
        case Step of
            1:
                begin
                    RP.SharedText.SetValue('vhictl');
                    NB2Controls(RP, 'hictl set');
                end;
            2:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    NB2Controls(RP, 'loctl set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('NB2Handler')]
    procedure NB2_RunRequestPage_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXY NB2 Base",
            Seeded('RXY NB2 Base', Report::"RXY NB2 Base", '<Field name="SharedText">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">seed</Field>');
        Observer.Expect('log', 'open: hictl=[seed] loctl=[seed];');
        Observer.Verify();
    end;

    [Test]
    procedure NB2_Execute_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Report.Execute(Report::"RXY NB2 Base", Seeded('RXY NB2 Base', Report::"RXY NB2 Base", '<Field name="SharedText">seed</Field>'));
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'base PreReport text=seed;lo 93038 PreReport text=seed;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NB2Handler')]
    procedure NB2_Run_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXY NB2 Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];base PreReport text=;lo 93038 PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NB2Handler')]
    procedure NB2_Run_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXY NB2 Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;lo 93038 PreReport text=vloctl;');
        Observer.Verify();
    end;

    // ---- NC1 (shape C: both request page only): the lower-id control (93041) is named like the variable, SharedText. ----

    local procedure NC1Controls(var RP: TestRequestPage "RXY NC1 Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.SharedText.Value() + ']');
    end;

    // Step 1: set the higher-id control. Step 2: set the lower-id control. Step 0: read only. Then OK.
    [RequestPageHandler]
    procedure NC1Handler(var RP: TestRequestPage "RXY NC1 Base")
    begin
        NC1Controls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    NC1Controls(RP, 'hictl set');
                end;
            2:
                begin
                    RP.SharedText.SetValue('vloctl');
                    NC1Controls(RP, 'loctl set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('NC1Handler')]
    procedure NC1_RunRequestPage_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXY NC1 Base",
            Seeded('RXY NC1 Base', Report::"RXY NC1 Base", '<Field name="SharedText">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">seed</Field>');
        Observer.Expect('log', 'open: hictl=[seed] loctl=[seed];');
        Observer.Verify();
    end;

    [Test]
    procedure NC1_Execute_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Report.Execute(Report::"RXY NC1 Base", Seeded('RXY NC1 Base', Report::"RXY NC1 Base", '<Field name="SharedText">seed</Field>'));
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'base PreReport text=seed;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NC1Handler')]
    procedure NC1_Run_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXY NC1 Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];base PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NC1Handler')]
    procedure NC1_Run_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXY NC1 Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;');
        Observer.Verify();
    end;

    // ---- NC2 (shape C: both request page only): the higher-id control (93045) is named like the variable, SharedText. ----

    local procedure NC2Controls(var RP: TestRequestPage "RXY NC2 Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.SharedText.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    // Step 1: set the higher-id control. Step 2: set the lower-id control. Step 0: read only. Then OK.
    [RequestPageHandler]
    procedure NC2Handler(var RP: TestRequestPage "RXY NC2 Base")
    begin
        NC2Controls(RP, 'open');
        case Step of
            1:
                begin
                    RP.SharedText.SetValue('vhictl');
                    NC2Controls(RP, 'hictl set');
                end;
            2:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    NC2Controls(RP, 'loctl set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('NC2Handler')]
    procedure NC2_RunRequestPage_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXY NC2 Base",
            Seeded('RXY NC2 Base', Report::"RXY NC2 Base", '<Field name="SharedText">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">seed</Field>');
        Observer.Expect('log', 'open: hictl=[seed] loctl=[seed];');
        Observer.Verify();
    end;

    [Test]
    procedure NC2_Execute_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Report.Execute(Report::"RXY NC2 Base", Seeded('RXY NC2 Base', Report::"RXY NC2 Base", '<Field name="SharedText">seed</Field>'));
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'base PreReport text=seed;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NC2Handler')]
    procedure NC2_Run_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXY NC2 Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];base PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('NC2Handler')]
    procedure NC2_Run_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXY NC2 Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;');
        Observer.Verify();
    end;

    // ---- SA (shape A on a SaveValues = true base page: lower id request page only, higher id OnPreReport). ----

    local procedure SAControls(var RP: TestRequestPage "RXY SA Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    // Step 1: set the higher-id control, OK. Step 2: set the lower-id control, OK. Step 3: Cancel. Step 4: OK.
    [RequestPageHandler]
    procedure SAHandler(var RP: TestRequestPage "RXY SA Base")
    begin
        SAControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('other');
                    RP.OK().Invoke();
                end;
            2:
                begin
                    RP.LoCtl.SetValue('kept');
                    RP.OK().Invoke();
                end;
            3:
                RP.Cancel().Invoke();
            4:
                RP.OK().Invoke();
        end;
    end;

    [Test]
    [HandlerFunctions('SAHandler')]
    procedure SA_SaveValues_OkClose_NextRuns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXY SA Base");
        Observer.Observe('set lo ok', Log.Take());
        Step := 3;
        Report.Run(Report::"RXY SA Base");
        Observer.Observe('next run cancel', Log.Take());
        Step := 4;
        Report.Run(Report::"RXY SA Base");
        Observer.Observe('next run ok', Log.Take());
        Step := 1;
        Report.Run(Report::"RXY SA Base");
        Observer.Observe('set hi ok', Log.Take());
        Step := 3;
        Report.Run(Report::"RXY SA Base");
        Observer.Observe('after hi cancel', Log.Take());
        Step := 4;
        Observer.Observe('runrequestpage options', Options(Report.RunRequestPage(Report::"RXY SA Base")));
        Observer.Observe('runrequestpage log', Log.Take());
        Observer.Expect('set lo ok', 'open: hictl=[] loctl=[];base PreReport text=kept;hi 93048 PreReport text=kept;');
        Observer.Expect('next run cancel', 'open: hictl=[kept] loctl=[kept];');
        Observer.Expect('next run ok', 'open: hictl=[kept] loctl=[kept];base PreReport text=kept;hi 93048 PreReport text=kept;');
        Observer.Expect('set hi ok', 'open: hictl=[kept] loctl=[kept];base PreReport text=kept;hi 93048 PreReport text=kept;');
        Observer.Expect('after hi cancel', 'open: hictl=[kept] loctl=[kept];');
        Observer.Expect('runrequestpage options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('runrequestpage log', 'open: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    // ---- SB (shape B on a SaveValues = true base page: lower id OnPreReport, higher id request page only). ----

    local procedure SBControls(var RP: TestRequestPage "RXY SB Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    // Step 1: set the higher-id control, OK. Step 2: set the lower-id control, OK. Step 3: Cancel. Step 4: OK.
    [RequestPageHandler]
    procedure SBHandler(var RP: TestRequestPage "RXY SB Base")
    begin
        SBControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('other');
                    RP.OK().Invoke();
                end;
            2:
                begin
                    RP.LoCtl.SetValue('kept');
                    RP.OK().Invoke();
                end;
            3:
                RP.Cancel().Invoke();
            4:
                RP.OK().Invoke();
        end;
    end;

    [Test]
    [HandlerFunctions('SBHandler')]
    procedure SB_SaveValues_OkClose_NextRuns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXY SB Base");
        Observer.Observe('set lo ok', Log.Take());
        Step := 3;
        Report.Run(Report::"RXY SB Base");
        Observer.Observe('next run cancel', Log.Take());
        Step := 4;
        Report.Run(Report::"RXY SB Base");
        Observer.Observe('next run ok', Log.Take());
        Step := 1;
        Report.Run(Report::"RXY SB Base");
        Observer.Observe('set hi ok', Log.Take());
        Step := 3;
        Report.Run(Report::"RXY SB Base");
        Observer.Observe('after hi cancel', Log.Take());
        Step := 4;
        Observer.Observe('runrequestpage options', Options(Report.RunRequestPage(Report::"RXY SB Base")));
        Observer.Observe('runrequestpage log', Log.Take());
        Observer.Expect('set lo ok', 'open: hictl=[] loctl=[];base PreReport text=kept;lo 93050 PreReport text=kept;');
        Observer.Expect('next run cancel', 'open: hictl=[kept] loctl=[kept];');
        Observer.Expect('next run ok', 'open: hictl=[kept] loctl=[kept];base PreReport text=kept;lo 93050 PreReport text=kept;');
        Observer.Expect('set hi ok', 'open: hictl=[kept] loctl=[kept];base PreReport text=kept;lo 93050 PreReport text=kept;');
        Observer.Expect('after hi cancel', 'open: hictl=[kept] loctl=[kept];');
        Observer.Expect('runrequestpage options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('runrequestpage log', 'open: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    // ---- SC (shape C on a SaveValues = true base page: both request page only). ----

    local procedure SCControls(var RP: TestRequestPage "RXY SC Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    // Step 1: set the higher-id control, OK. Step 2: set the lower-id control, OK. Step 3: Cancel. Step 4: OK.
    [RequestPageHandler]
    procedure SCHandler(var RP: TestRequestPage "RXY SC Base")
    begin
        SCControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('other');
                    RP.OK().Invoke();
                end;
            2:
                begin
                    RP.LoCtl.SetValue('kept');
                    RP.OK().Invoke();
                end;
            3:
                RP.Cancel().Invoke();
            4:
                RP.OK().Invoke();
        end;
    end;

    [Test]
    [HandlerFunctions('SCHandler')]
    procedure SC_SaveValues_OkClose_NextRuns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXY SC Base");
        Observer.Observe('set lo ok', Log.Take());
        Step := 3;
        Report.Run(Report::"RXY SC Base");
        Observer.Observe('next run cancel', Log.Take());
        Step := 4;
        Report.Run(Report::"RXY SC Base");
        Observer.Observe('next run ok', Log.Take());
        Step := 1;
        Report.Run(Report::"RXY SC Base");
        Observer.Observe('set hi ok', Log.Take());
        Step := 3;
        Report.Run(Report::"RXY SC Base");
        Observer.Observe('after hi cancel', Log.Take());
        Step := 4;
        Observer.Observe('runrequestpage options', Options(Report.RunRequestPage(Report::"RXY SC Base")));
        Observer.Observe('runrequestpage log', Log.Take());
        Observer.Expect('set lo ok', 'open: hictl=[] loctl=[];base PreReport text=kept;');
        Observer.Expect('next run cancel', 'open: hictl=[kept] loctl=[kept];');
        Observer.Expect('next run ok', 'open: hictl=[kept] loctl=[kept];base PreReport text=kept;');
        Observer.Expect('set hi ok', 'open: hictl=[kept] loctl=[kept];base PreReport text=kept;');
        Observer.Expect('after hi cancel', 'open: hictl=[kept] loctl=[kept];');
        Observer.Expect('runrequestpage options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('runrequestpage log', 'open: hictl=[] loctl=[];');
        Observer.Verify();
    end;
}
