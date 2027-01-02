// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testrequestpage/testrequestpage-saveasxml-method
// Scope: in-scope, but ONLY for a Target = OnPrem app (File, TemporaryPath)
// Fixtures used: Probe Observer (codeunit 69160); own objects 98120 - 98130
// Probe (runner PR 10269 review round 3, H2; al-runner issue 6924): two report extensions each put a request page control on the same
//   protected Text[30] variable of a SaveValues = true base report that no base control shows (shapes of
//   ../../../al-language/reports/extensions/ReportExtRequestPageMixedMirror.al):
//   - XA: the lower id has a request page section only, the higher id OnPreReport; XB: the lower id OnPreReport, the higher id a
//     request page section only; XC: both a request page section only.
//   One sequence per shape: set the lower-id control and close with TestRequestPage.SaveAsXml; next run Cancel; next run SaveAsXml
//   without SetValue; set the higher-id control and close with SaveAsXml; next run Cancel; then RunRequestPage with no parameters text.
//   ReportExtSaveValuesSharedVariable.al pins the SaveAsXml close for one run-changing extension.
// Facts (local BC 27.5, 28.5 and 29.0, same values on all three):
//   - In XA, XB and XC the SaveAsXml close runs the report with the lower-id value (base OnPreReport and the run-changing extension's
//     OnPreReport see it) and saves it: the next run opens with it in both controls, and a SaveAsXml without SetValue runs with it.
//   - A SetValue on the higher-id control before SaveAsXml changes nothing: the run sees the saved lower-id value, and the next run still
//     opens with it.
//   - RunRequestPage with no parameters text opens with the defaults (empty) and returns <Field name="SharedText" />.
// Not measured: the content of the SaveAsXml parameters file (it holds user-specific report parameters, not the request page options);
//   shapes D, E and F; other value types than Text[30].
// BC versions: 27, 28, 29

codeunit 98120 "RXZ Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;
}


// XA (shape A on a SaveValues = true base page: lower id request page only, higher id OnPreReport).
report 98122 "RXZ XA Base"
{
    ProcessingOnly = false;
    UsageCategory = None;

    dataset
    {
        dataitem(One; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Num; Number) { }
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
        Log: Codeunit "RXZ Log";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText);
    end;
}

reportextension 98123 "RXZ XA Lo Plain" extends "RXZ XA Base"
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

reportextension 98124 "RXZ XA Hi Run" extends "RXZ XA Base"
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
        Log: Codeunit "RXZ Log";

    trigger OnPreReport()
    begin
        Log.Add('hi 98124 PreReport text=' + SharedText);
    end;
}


// XB (shape B on a SaveValues = true base page: lower id OnPreReport, higher id request page only).
report 98125 "RXZ XB Base"
{
    ProcessingOnly = false;
    UsageCategory = None;

    dataset
    {
        dataitem(One; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Num; Number) { }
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
        Log: Codeunit "RXZ Log";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText);
    end;
}

reportextension 98126 "RXZ XB Lo Run" extends "RXZ XB Base"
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
        Log: Codeunit "RXZ Log";

    trigger OnPreReport()
    begin
        Log.Add('lo 98126 PreReport text=' + SharedText);
    end;
}

reportextension 98127 "RXZ XB Hi Plain" extends "RXZ XB Base"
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


// XC (shape C on a SaveValues = true base page: both request page only).
report 98128 "RXZ XC Base"
{
    ProcessingOnly = false;
    UsageCategory = None;

    dataset
    {
        dataitem(One; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Num; Number) { }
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
        Log: Codeunit "RXZ Log";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText);
    end;
}

reportextension 98129 "RXZ XC Lo Plain" extends "RXZ XC Base"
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

reportextension 98130 "RXZ XC Hi Plain" extends "RXZ XC Base"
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

codeunit 98121 "RXZ SaveValues Mixed Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RXZ Log";
        ParametersFile: Text;
        DataFile: Text;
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

    local procedure Prepare()
    begin
        Commit();
        ParametersFile := TemporaryPath() + 'rxz-params.xml';
        DataFile := TemporaryPath() + 'rxz-data.xml';
        if Exists(ParametersFile) then
            Erase(ParametersFile);
        if Exists(DataFile) then
            Erase(DataFile);
    end;

    local procedure RunStep(var Observer: Codeunit "Probe Observer"; Name: Text; NewStep: Integer; ReportId: Integer)
    begin
        Prepare();
        Step := NewStep;
        Report.Run(ReportId);
        Observer.Observe(Name + ' log', Log.Take());
    end;

    // ---- XA (shape A on a SaveValues = true base page: lower id request page only, higher id OnPreReport). ----

    local procedure XAControls(var RP: TestRequestPage "RXZ XA Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    // Step 1: set the higher-id control, SaveAsXml. Step 2: set the lower-id control, SaveAsXml. Step 3: Cancel. Step 4: SaveAsXml only.
    // Step 5: OK.
    [RequestPageHandler]
    procedure XAHandler(var RP: TestRequestPage "RXZ XA Base")
    begin
        XAControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('other');
                    RP.SaveAsXml(ParametersFile, DataFile);
                end;
            2:
                begin
                    RP.LoCtl.SetValue('kept');
                    RP.SaveAsXml(ParametersFile, DataFile);
                end;
            3:
                RP.Cancel().Invoke();
            4:
                RP.SaveAsXml(ParametersFile, DataFile);
            5:
                RP.OK().Invoke();
        end;
    end;

    [Test]
    [HandlerFunctions('XAHandler')]
    procedure XA_SaveValues_SaveAsXmlClose_NextRuns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        RunStep(Observer, 'set lo saveasxml', 2, Report::"RXZ XA Base");
        RunStep(Observer, 'next run cancel', 3, Report::"RXZ XA Base");
        RunStep(Observer, 'saveasxml only', 4, Report::"RXZ XA Base");
        RunStep(Observer, 'set hi saveasxml', 1, Report::"RXZ XA Base");
        RunStep(Observer, 'after hi cancel', 3, Report::"RXZ XA Base");
        Step := 5;
        Observer.Observe('runrequestpage options', Options(Report.RunRequestPage(Report::"RXZ XA Base")));
        Observer.Observe('runrequestpage log', Log.Take());
        Observer.Expect('set lo saveasxml log', 'open: hictl=[] loctl=[];base PreReport text=kept;hi 98124 PreReport text=kept;');
        Observer.Expect('next run cancel log', 'open: hictl=[kept] loctl=[kept];');
        Observer.Expect('saveasxml only log', 'open: hictl=[kept] loctl=[kept];base PreReport text=kept;hi 98124 PreReport text=kept;');
        Observer.Expect('set hi saveasxml log', 'open: hictl=[kept] loctl=[kept];base PreReport text=kept;hi 98124 PreReport text=kept;');
        Observer.Expect('after hi cancel log', 'open: hictl=[kept] loctl=[kept];');
        Observer.Expect('runrequestpage options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('runrequestpage log', 'open: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    // ---- XB (shape B on a SaveValues = true base page: lower id OnPreReport, higher id request page only). ----

    local procedure XBControls(var RP: TestRequestPage "RXZ XB Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    // Step 1: set the higher-id control, SaveAsXml. Step 2: set the lower-id control, SaveAsXml. Step 3: Cancel. Step 4: SaveAsXml only.
    // Step 5: OK.
    [RequestPageHandler]
    procedure XBHandler(var RP: TestRequestPage "RXZ XB Base")
    begin
        XBControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('other');
                    RP.SaveAsXml(ParametersFile, DataFile);
                end;
            2:
                begin
                    RP.LoCtl.SetValue('kept');
                    RP.SaveAsXml(ParametersFile, DataFile);
                end;
            3:
                RP.Cancel().Invoke();
            4:
                RP.SaveAsXml(ParametersFile, DataFile);
            5:
                RP.OK().Invoke();
        end;
    end;

    [Test]
    [HandlerFunctions('XBHandler')]
    procedure XB_SaveValues_SaveAsXmlClose_NextRuns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        RunStep(Observer, 'set lo saveasxml', 2, Report::"RXZ XB Base");
        RunStep(Observer, 'next run cancel', 3, Report::"RXZ XB Base");
        RunStep(Observer, 'saveasxml only', 4, Report::"RXZ XB Base");
        RunStep(Observer, 'set hi saveasxml', 1, Report::"RXZ XB Base");
        RunStep(Observer, 'after hi cancel', 3, Report::"RXZ XB Base");
        Step := 5;
        Observer.Observe('runrequestpage options', Options(Report.RunRequestPage(Report::"RXZ XB Base")));
        Observer.Observe('runrequestpage log', Log.Take());
        Observer.Expect('set lo saveasxml log', 'open: hictl=[] loctl=[];base PreReport text=kept;lo 98126 PreReport text=kept;');
        Observer.Expect('next run cancel log', 'open: hictl=[kept] loctl=[kept];');
        Observer.Expect('saveasxml only log', 'open: hictl=[kept] loctl=[kept];base PreReport text=kept;lo 98126 PreReport text=kept;');
        Observer.Expect('set hi saveasxml log', 'open: hictl=[kept] loctl=[kept];base PreReport text=kept;lo 98126 PreReport text=kept;');
        Observer.Expect('after hi cancel log', 'open: hictl=[kept] loctl=[kept];');
        Observer.Expect('runrequestpage options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('runrequestpage log', 'open: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    // ---- XC (shape C on a SaveValues = true base page: both request page only). ----

    local procedure XCControls(var RP: TestRequestPage "RXZ XC Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + '] loctl=[' + RP.LoCtl.Value() + ']');
    end;

    // Step 1: set the higher-id control, SaveAsXml. Step 2: set the lower-id control, SaveAsXml. Step 3: Cancel. Step 4: SaveAsXml only.
    // Step 5: OK.
    [RequestPageHandler]
    procedure XCHandler(var RP: TestRequestPage "RXZ XC Base")
    begin
        XCControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('other');
                    RP.SaveAsXml(ParametersFile, DataFile);
                end;
            2:
                begin
                    RP.LoCtl.SetValue('kept');
                    RP.SaveAsXml(ParametersFile, DataFile);
                end;
            3:
                RP.Cancel().Invoke();
            4:
                RP.SaveAsXml(ParametersFile, DataFile);
            5:
                RP.OK().Invoke();
        end;
    end;

    [Test]
    [HandlerFunctions('XCHandler')]
    procedure XC_SaveValues_SaveAsXmlClose_NextRuns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Start();
        RunStep(Observer, 'set lo saveasxml', 2, Report::"RXZ XC Base");
        RunStep(Observer, 'next run cancel', 3, Report::"RXZ XC Base");
        RunStep(Observer, 'saveasxml only', 4, Report::"RXZ XC Base");
        RunStep(Observer, 'set hi saveasxml', 1, Report::"RXZ XC Base");
        RunStep(Observer, 'after hi cancel', 3, Report::"RXZ XC Base");
        Step := 5;
        Observer.Observe('runrequestpage options', Options(Report.RunRequestPage(Report::"RXZ XC Base")));
        Observer.Observe('runrequestpage log', Log.Take());
        Observer.Expect('set lo saveasxml log', 'open: hictl=[] loctl=[];base PreReport text=kept;');
        Observer.Expect('next run cancel log', 'open: hictl=[kept] loctl=[kept];');
        Observer.Expect('saveasxml only log', 'open: hictl=[kept] loctl=[kept];base PreReport text=kept;');
        Observer.Expect('set hi saveasxml log', 'open: hictl=[kept] loctl=[kept];base PreReport text=kept;');
        Observer.Expect('after hi cancel log', 'open: hictl=[kept] loctl=[kept];');
        Observer.Expect('runrequestpage options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('runrequestpage log', 'open: hictl=[] loctl=[];');
        Observer.Verify();
    end;
}
