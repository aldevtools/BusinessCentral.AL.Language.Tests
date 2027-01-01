// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 92784 - 92797; SH Trace (codeunit 53001)
// Probe (runner PR 10269 review round 2, H1; al-runner issue 6924): two report extensions each put a request page control on the same
//   protected variable of the base report that no base control shows. ReportExtRequestPageSharedVariable.al pins the shape where both
//   extensions change the run (each has OnPreReport). Here one fact changes per shape: whether each extension changes the run.
//   - A: the lower id has a request page section only; the higher id also has OnPreReport.
//   - B: the lower id has OnPreReport; the higher id has a request page section only.
//   - C: both have a request page section only (reference).
//   - D: the lower id changes the run with a procedure only (no trigger); the higher id has a request page section only.
//   Shapes A to C: set the higher-id control, the lower-id control, both in each order; the live value of the other control, the value
//   the base OnPreReport (and the run-changing extension's OnPreReport) sees, the RunRequestPage parameters text, and seeding by the
//   variable name and by each control name. Shape D: the two single sets only (no orders, no seeds).
//   ReportExtRequestPageMixedMirrorMore.al adds the same pairs with the higher id declared first (addfirst), a control named like the
//   variable, and SaveValues = true; ../../../al-language-onprem/reports/layouts-saveas/ReportExtSaveValuesMixedMirror.al the SaveAsXml close.
// Facts (local BC 27.5, 28.5 and 29.0, same values on all three):
//   - In every shape only the control of the extension with the LOWEST object id writes the variable. Whether an extension changes the
//     run (OnPreReport, a procedure) or has a request page section only does not matter.
//   - A SetValue on the higher-id control changes nothing: neither its own Value(), nor the lower-id control, nor what OnPreReport sees,
//     nor the parameters text. Set after the lower-id control, it keeps the lower-id value everywhere.
//   - A SetValue on the lower-id control shows at once in both controls and reaches the base and extension OnPreReport.
//   - The parameters text lists the variable once, under the variable name. Seeding by the variable name fills both controls; seeding
//     by either control name fills nothing.
// Not measured: extensions from different apps; a run change through a dataset or rendering section only (D covers the procedure kind);
//   a base control on the variable (pinned by W3RpExtRequestPage.al); D's orders and seeds.
// BC versions: 27, 28, 29

// A: the lower id (92786) has a request page section only; the higher id (92787) also has OnPreReport.
report 92785 "RXX A Base"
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

reportextension 92786 "RXX A Lo Plain" extends "RXX A Base"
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

reportextension 92787 "RXX A Hi Run" extends "RXX A Base"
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
        Log.Add('hi 92787 PreReport text=' + SharedText);
    end;
}

// B: the lower id (92789) has OnPreReport; the higher id (92790) has a request page section only.
report 92788 "RXX B Base"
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

reportextension 92789 "RXX B Lo Run" extends "RXX B Base"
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
        Log.Add('lo 92789 PreReport text=' + SharedText);
    end;
}

reportextension 92790 "RXX B Hi Plain" extends "RXX B Base"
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

// C: both extensions (92792, 92793) have a request page section only.
report 92791 "RXX C Base"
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

reportextension 92792 "RXX C Lo Plain" extends "RXX C Base"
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

reportextension 92793 "RXX C Hi Plain" extends "RXX C Base"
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

// D: the lower id (92795) changes the run with a procedure only; the higher id (92796) has a request page section only.
report 92794 "RXX D Base"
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

reportextension 92795 "RXX D Lo Proc" extends "RXX D Base"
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

    procedure SharedTextLength(): Integer
    begin
        exit(StrLen(SharedText));
    end;
}

reportextension 92796 "RXX D Hi Plain" extends "RXX D Base"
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

codeunit 92797 "RXX Mixed Mirror Probe"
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

    // ---- A: the lower id (92786) has a request page section only; the higher id (92787) also has OnPreReport. ----

    local procedure AControls(var RP: TestRequestPage "RXX A Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure AHandler(var RP: TestRequestPage "RXX A Base")
    begin
        AControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    AControls(RP, 'hictl set');
                end;
            2:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    AControls(RP, 'loctl set');
                end;
            3:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    AControls(RP, 'hictl set');
                    RP.LoCtl.SetValue('vloctl');
                    AControls(RP, 'loctl set');
                end;
            4:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    AControls(RP, 'loctl set');
                    RP.HiCtl.SetValue('vhictl');
                    AControls(RP, 'hictl set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('AHandler')]
    procedure A_Run_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXX A Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];base PreReport text=;hi 92787 PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('AHandler')]
    procedure A_Run_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXX A Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;hi 92787 PreReport text=vloctl;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('AHandler')]
    procedure A_Run_SetHiThenLo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 3;
        Report.Run(Report::"RXX A Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;hi 92787 PreReport text=vloctl;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('AHandler')]
    procedure A_Run_SetLoThenHi()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 4;
        Report.Run(Report::"RXX A Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];hictl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;hi 92787 PreReport text=vloctl;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('AHandler')]
    procedure A_RunRequestPage_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX A Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('AHandler')]
    procedure A_RunRequestPage_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX A Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vloctl</Field>');
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('AHandler')]
    procedure A_RunRequestPage_SetHiThenLo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 3;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX A Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vloctl</Field>');
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('AHandler')]
    procedure A_RunRequestPage_SetLoThenHi()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 4;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX A Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vloctl</Field>');
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];hictl set: hictl=[vloctl] loctl=[vloctl];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('AHandler')]
    procedure A_RunRequestPage_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX A Base",
            Seeded('RXX A Base', Report::"RXX A Base", '<Field name="SharedText">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">seed</Field>');
        Observer.Expect('log', 'open: hictl=[seed] loctl=[seed];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('AHandler')]
    procedure A_RunRequestPage_SeededByLoCtlName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX A Base",
            Seeded('RXX A Base', Report::"RXX A Base", '<Field name="LoCtl">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('AHandler')]
    procedure A_RunRequestPage_SeededByHiCtlName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX A Base",
            Seeded('RXX A Base', Report::"RXX A Base", '<Field name="HiCtl">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    // ---- B: the lower id (92789) has OnPreReport; the higher id (92790) has a request page section only. ----

    local procedure BControls(var RP: TestRequestPage "RXX B Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure BHandler(var RP: TestRequestPage "RXX B Base")
    begin
        BControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    BControls(RP, 'hictl set');
                end;
            2:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    BControls(RP, 'loctl set');
                end;
            3:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    BControls(RP, 'hictl set');
                    RP.LoCtl.SetValue('vloctl');
                    BControls(RP, 'loctl set');
                end;
            4:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    BControls(RP, 'loctl set');
                    RP.HiCtl.SetValue('vhictl');
                    BControls(RP, 'hictl set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('BHandler')]
    procedure B_Run_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXX B Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];base PreReport text=;lo 92789 PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BHandler')]
    procedure B_Run_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXX B Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;lo 92789 PreReport text=vloctl;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BHandler')]
    procedure B_Run_SetHiThenLo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 3;
        Report.Run(Report::"RXX B Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;lo 92789 PreReport text=vloctl;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BHandler')]
    procedure B_Run_SetLoThenHi()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 4;
        Report.Run(Report::"RXX B Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];hictl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;lo 92789 PreReport text=vloctl;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BHandler')]
    procedure B_RunRequestPage_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX B Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BHandler')]
    procedure B_RunRequestPage_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX B Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vloctl</Field>');
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BHandler')]
    procedure B_RunRequestPage_SetHiThenLo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 3;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX B Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vloctl</Field>');
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BHandler')]
    procedure B_RunRequestPage_SetLoThenHi()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 4;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX B Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vloctl</Field>');
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];hictl set: hictl=[vloctl] loctl=[vloctl];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BHandler')]
    procedure B_RunRequestPage_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX B Base",
            Seeded('RXX B Base', Report::"RXX B Base", '<Field name="SharedText">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">seed</Field>');
        Observer.Expect('log', 'open: hictl=[seed] loctl=[seed];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BHandler')]
    procedure B_RunRequestPage_SeededByLoCtlName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX B Base",
            Seeded('RXX B Base', Report::"RXX B Base", '<Field name="LoCtl">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BHandler')]
    procedure B_RunRequestPage_SeededByHiCtlName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX B Base",
            Seeded('RXX B Base', Report::"RXX B Base", '<Field name="HiCtl">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    // ---- C: both extensions (92792, 92793) have a request page section only. ----

    local procedure CControls(var RP: TestRequestPage "RXX C Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure CHandler(var RP: TestRequestPage "RXX C Base")
    begin
        CControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    CControls(RP, 'hictl set');
                end;
            2:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    CControls(RP, 'loctl set');
                end;
            3:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    CControls(RP, 'hictl set');
                    RP.LoCtl.SetValue('vloctl');
                    CControls(RP, 'loctl set');
                end;
            4:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    CControls(RP, 'loctl set');
                    RP.HiCtl.SetValue('vhictl');
                    CControls(RP, 'hictl set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('CHandler')]
    procedure C_Run_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXX C Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];base PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CHandler')]
    procedure C_Run_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXX C Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CHandler')]
    procedure C_Run_SetHiThenLo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 3;
        Report.Run(Report::"RXX C Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CHandler')]
    procedure C_Run_SetLoThenHi()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 4;
        Report.Run(Report::"RXX C Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];hictl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CHandler')]
    procedure C_RunRequestPage_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX C Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CHandler')]
    procedure C_RunRequestPage_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX C Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vloctl</Field>');
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CHandler')]
    procedure C_RunRequestPage_SetHiThenLo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 3;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX C Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vloctl</Field>');
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CHandler')]
    procedure C_RunRequestPage_SetLoThenHi()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 4;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX C Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vloctl</Field>');
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];hictl set: hictl=[vloctl] loctl=[vloctl];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CHandler')]
    procedure C_RunRequestPage_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX C Base",
            Seeded('RXX C Base', Report::"RXX C Base", '<Field name="SharedText">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">seed</Field>');
        Observer.Expect('log', 'open: hictl=[seed] loctl=[seed];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CHandler')]
    procedure C_RunRequestPage_SeededByLoCtlName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX C Base",
            Seeded('RXX C Base', Report::"RXX C Base", '<Field name="LoCtl">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CHandler')]
    procedure C_RunRequestPage_SeededByHiCtlName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX C Base",
            Seeded('RXX C Base', Report::"RXX C Base", '<Field name="HiCtl">seed</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    // ---- D: the lower id (92795) changes the run with a procedure only; the higher id (92796) has a request page section only. ----

    local procedure DControls(var RP: TestRequestPage "RXX D Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure DHandler(var RP: TestRequestPage "RXX D Base")
    begin
        DControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    DControls(RP, 'hictl set');
                end;
            2:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    DControls(RP, 'loctl set');
                end;
            3:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    DControls(RP, 'hictl set');
                    RP.LoCtl.SetValue('vloctl');
                    DControls(RP, 'loctl set');
                end;
            4:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    DControls(RP, 'loctl set');
                    RP.HiCtl.SetValue('vhictl');
                    DControls(RP, 'hictl set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('DHandler')]
    procedure D_Run_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXX D Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];base PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DHandler')]
    procedure D_Run_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXX D Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DHandler')]
    procedure D_RunRequestPage_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX D Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DHandler')]
    procedure D_RunRequestPage_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXX D Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vloctl</Field>');
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];');
        Observer.Verify();
    end;
}
