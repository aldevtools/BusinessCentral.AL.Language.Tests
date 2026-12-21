// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 92741 - 92758 and 92780 - 92783; SH Trace (codeunit 53001)
// Probe (runner PR 10269 review round 1, H3; al-runner issue 6924): request page controls of report extensions that change the run
//   (they have OnPreReport) on a protected variable of the base report that no base control shows. W3RpExtRequestPage.al (W9 part)
//   pins one extension control per variable, Integer and Text[30], no SaveValues. Here:
//   - two extensions, each with a control on the same variable (Text[30] and Integer): set one, set the other then the first; the live
//     value of the other control, the value OnPreReport of the base and of both extensions sees, the RunRequestPage parameters text,
//     and a parameters text that seeds the variable;
//   - one extension with two controls on the same variable;
//   - other value types: Decimal, Date, Boolean, Option, Enum, Code[10];
//   - a SaveValues = true base page closed with OK, then the next run;
//   - which control writes when two or three extensions each bind one: id order against declaration order and page position.
// Facts (local BC 27.5, 28.5 and 29.0, same values on all three):
//   - Several controls on one such variable: only the controls of the extension with the LOWEST object id write it. A SetValue on a
//     control of a higher-id extension changes nothing: neither its own Value(), nor the other controls, nor the run, nor the parameters
//     text. Declaration order in the file and position on the page (addfirst) do not change this. A control of the lowest-id extension
//     writes the variable and every control on it (of any extension) shows the new value at once.
//   - Two controls of ONE extension on one variable: both write; each SetValue shows in both; the last one wins.
//   - The parameters text lists the variable once, under the variable name; seeding by the variable name fills every control, seeding by
//     the control name of the higher-id extension fills nothing.
//   - Decimal, Date, Boolean, Option, Enum and Code[10] controls reach the run like Integer and Text (Code is uppercased); the parameters
//     text writes 12.5, 2026-03-15, true / false, the option and enum ordinals (2, 1), ABC; an unset Date and Code are empty elements.
//   - SaveValues = true, OK close: the next run opens with the saved base and extension values; Cancel then OK keeps them. RunRequestPage
//     with no parameters text opens with the defaults (0, empty) and returns them, not the saved values.
// BC versions: 27, 28, 29

enum 92742 "RXM Kind"
{
    Extensible = false;

    value(0; Alpha) { }
    value(1; Beta) { }
    value(2; Gamma) { }
}

// Two extensions, one control each on SharedText and on SharedInt.
report 92743 "RXM Two Ext Base"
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
        SharedInt: Integer;

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText + ' int=' + Format(SharedInt));
    end;
}

reportextension 92744 "RXM Two Ext E1" extends "RXM Two Ext Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(E1Text; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'E1 text';
                }
                field(E1Int; SharedInt)
                {
                    ApplicationArea = All;
                    Caption = 'E1 int';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('e1 PreReport text=' + SharedText + ' int=' + Format(SharedInt));
    end;
}

reportextension 92745 "RXM Two Ext E2" extends "RXM Two Ext Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(E2Text; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'E2 text';
                }
                field(E2Int; SharedInt)
                {
                    ApplicationArea = All;
                    Caption = 'E2 int';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('e2 PreReport text=' + SharedText + ' int=' + Format(SharedInt));
    end;
}

// One extension with two controls on SharedText and two on SharedInt.
report 92746 "RXM One Ext Base"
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
        SharedInt: Integer;

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport text=' + SharedText + ' int=' + Format(SharedInt));
    end;
}

reportextension 92747 "RXM One Ext E" extends "RXM One Ext Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(FirstText; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'First text';
                }
                field(SecondText; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'Second text';
                }
                field(FirstInt; SharedInt)
                {
                    ApplicationArea = All;
                    Caption = 'First int';
                }
                field(SecondInt; SharedInt)
                {
                    ApplicationArea = All;
                    Caption = 'Second int';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('ext PreReport text=' + SharedText + ' int=' + Format(SharedInt));
    end;
}

// One extension, one control per value type, on variables no base control shows.
report 92748 "RXM Types Base"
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
        NoDec: Decimal;
        NoDate: Date;
        NoBool: Boolean;
        NoOpt: Option Alpha,Beta,Gamma;
        NoEnum: Enum "RXM Kind";
        NoCode: Code[10];

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport dec=' + Format(NoDec) + ' date=' + Format(NoDate, 0, 9) + ' bool=' + Format(NoBool) + ' opt=' + Format(NoOpt) +
            ' optno=' + Format(NoOpt, 0, 2) + ' enum=' + Format(NoEnum) + ' code=' + NoCode);
    end;
}

reportextension 92750 "RXM Types E" extends "RXM Types Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(DecCtl; NoDec)
                {
                    ApplicationArea = All;
                    Caption = 'Decimal';
                }
                field(DateCtl; NoDate)
                {
                    ApplicationArea = All;
                    Caption = 'Date';
                }
                field(BoolCtl; NoBool)
                {
                    ApplicationArea = All;
                    Caption = 'Boolean';
                }
                field(OptCtl; NoOpt)
                {
                    ApplicationArea = All;
                    Caption = 'Option';
                }
                field(EnumCtl; NoEnum)
                {
                    ApplicationArea = All;
                    Caption = 'Enum';
                }
                field(CodeCtl; NoCode)
                {
                    ApplicationArea = All;
                    Caption = 'Code';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('ext PreReport dec=' + Format(NoDec) + ' date=' + Format(NoDate, 0, 9) + ' bool=' + Format(NoBool) + ' opt=' + Format(NoOpt) +
            ' enum=' + Format(NoEnum) + ' code=' + NoCode);
    end;
}

// SaveValues = true base page; the extension's controls on SavedText and SavedInt (no base control).
report 92751 "RXM Saved Base"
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
        SavedText: Text[30];
        SavedInt: Integer;

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('base PreReport base=' + Format(BaseVal) + ' text=' + SavedText + ' int=' + Format(SavedInt));
    end;
}

reportextension 92752 "RXM Saved E" extends "RXM Saved Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(SavText; SavedText)
                {
                    ApplicationArea = All;
                    Caption = 'Saved text';
                }
                field(SavInt; SavedInt)
                {
                    ApplicationArea = All;
                    Caption = 'Saved int';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('ext PreReport text=' + SavedText + ' int=' + Format(SavedInt));
    end;
}

// Two extensions, one control each on SharedText; the higher id (92755) is declared first.
report 92753 "RXM TwoRev Base"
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

reportextension 92755 "RXM TwoRev Hi" extends "RXM TwoRev Base"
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
        Log.Add('hi 92755 PreReport text=' + SharedText);
    end;
}

reportextension 92754 "RXM TwoRev Lo" extends "RXM TwoRev Base"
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
        Log.Add('lo 92754 PreReport text=' + SharedText);
    end;
}

// Two extensions, one control each on SharedText; the higher id (92758) adds its control first on the page (addfirst).
report 92756 "RXM TwoPos Base"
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

reportextension 92757 "RXM TwoPos Lo" extends "RXM TwoPos Base"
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
        Log.Add('lo 92757 PreReport text=' + SharedText);
    end;
}

reportextension 92758 "RXM TwoPos Hi" extends "RXM TwoPos Base"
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
        Log.Add('hi 92758 PreReport text=' + SharedText);
    end;
}

// Three extensions, one control each on SharedText.
report 92780 "RXM Three Base"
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

reportextension 92781 "RXM Three E1" extends "RXM Three Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(C1; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'C1';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('e1 92781 PreReport text=' + SharedText);
    end;
}

reportextension 92782 "RXM Three E2" extends "RXM Three Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(C2; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'C2';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('e2 92782 PreReport text=' + SharedText);
    end;
}

reportextension 92783 "RXM Three E3" extends "RXM Three Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(C3; SharedText)
                {
                    ApplicationArea = All;
                    Caption = 'C3';
                }
            }
        }
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('e3 92783 PreReport text=' + SharedText);
    end;
}


codeunit 92749 "RXM Mirror Probe"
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

    // ---- two extensions, one control each on the same variable ----

    local procedure TwoControls(var RP: TestRequestPage "RXM Two Ext Base"; Name: Text)
    begin
        Log.Add(Name + ': e1text=[' + RP.E1Text.Value() + '] e2text=[' + RP.E2Text.Value() + '] e1int=[' + RP.E1Int.Value() + '] e2int=[' + RP.E2Int.Value() + ']');
    end;

    [RequestPageHandler]
    procedure TwoExtHandler(var RP: TestRequestPage "RXM Two Ext Base")
    begin
        TwoControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.E1Text.SetValue('one');
                    RP.E1Int.SetValue(4);
                    TwoControls(RP, 'e1 set');
                end;
            2:
                begin
                    RP.E2Text.SetValue('two');
                    RP.E2Int.SetValue(6);
                    TwoControls(RP, 'e2 set');
                    RP.E1Text.SetValue('one');
                    RP.E1Int.SetValue(4);
                    TwoControls(RP, 'e1 set');
                end;
            3:
                begin
                    RP.E2Text.SetValue('two');
                    RP.E2Int.SetValue(6);
                    TwoControls(RP, 'e2 set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('TwoExtHandler')]
    procedure TwoExt_Run_SetFirstExtension()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXM Two Ext Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: e1text=[] e2text=[] e1int=[0] e2int=[0];e1 set: e1text=[one] e2text=[one] e1int=[4] e2int=[4];base PreReport text=one int=4;e1 PreReport text=one int=4;e2 PreReport text=one int=4;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoExtHandler')]
    procedure TwoExt_Run_SetSecondExtension()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 3;
        Report.Run(Report::"RXM Two Ext Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: e1text=[] e2text=[] e1int=[0] e2int=[0];e2 set: e1text=[] e2text=[] e1int=[0] e2int=[0];base PreReport text= int=0;e1 PreReport text= int=0;e2 PreReport text= int=0;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoExtHandler')]
    procedure TwoExt_Run_SetSecondThenFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXM Two Ext Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: e1text=[] e2text=[] e1int=[0] e2int=[0];e2 set: e1text=[] e2text=[] e1int=[0] e2int=[0];e1 set: e1text=[one] e2text=[one] e1int=[4] e2int=[4];base PreReport text=one int=4;e1 PreReport text=one int=4;e2 PreReport text=one int=4;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoExtHandler')]
    procedure TwoExt_RunRequestPage_SetFirstExtension()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM Two Ext Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">one</Field><Field name="SharedInt">4</Field>');
        Observer.Expect('log', 'open: e1text=[] e2text=[] e1int=[0] e2int=[0];e1 set: e1text=[one] e2text=[one] e1int=[4] e2int=[4];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoExtHandler')]
    procedure TwoExt_RunRequestPage_SetSecondExtension()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 3;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM Two Ext Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" /><Field name="SharedInt">0</Field>');
        Observer.Expect('log', 'open: e1text=[] e2text=[] e1int=[0] e2int=[0];e2 set: e1text=[] e2text=[] e1int=[0] e2int=[0];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoExtHandler')]
    procedure TwoExt_RunRequestPage_SetSecondThenFirst()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM Two Ext Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">one</Field><Field name="SharedInt">4</Field>');
        Observer.Expect('log', 'open: e1text=[] e2text=[] e1int=[0] e2int=[0];e2 set: e1text=[] e2text=[] e1int=[0] e2int=[0];e1 set: e1text=[one] e2text=[one] e1int=[4] e2int=[4];');
        Observer.Verify();
    end;

    // A parameters text that names the variable seeds the controls; nothing is set in the handler.
    [Test]
    [HandlerFunctions('TwoExtHandler')]
    procedure TwoExt_RunRequestPage_SeededByVariableName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM Two Ext Base",
            Seeded('RXM Two Ext Base', Report::"RXM Two Ext Base", '<Field name="SharedText">seed</Field><Field name="SharedInt">8</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">seed</Field><Field name="SharedInt">8</Field>');
        Observer.Expect('log', 'open: e1text=[seed] e2text=[seed] e1int=[8] e2int=[8];');
        Observer.Verify();
    end;

    // The same, seeded by the control names of the second extension.
    [Test]
    [HandlerFunctions('TwoExtHandler')]
    procedure TwoExt_RunRequestPage_SeededBySecondControlName()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM Two Ext Base",
            Seeded('RXM Two Ext Base', Report::"RXM Two Ext Base", '<Field name="E2Text">seed</Field><Field name="E2Int">8</Field>'))));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" /><Field name="SharedInt">0</Field>');
        Observer.Expect('log', 'open: e1text=[] e2text=[] e1int=[0] e2int=[0];');
        Observer.Verify();
    end;

    // ---- one extension, two controls on the same variable ----

    local procedure OneControls(var RP: TestRequestPage "RXM One Ext Base"; Name: Text)
    begin
        Log.Add(Name + ': firsttext=[' + RP.FirstText.Value() + '] secondtext=[' + RP.SecondText.Value() + '] firstint=[' + RP.FirstInt.Value() + '] secondint=[' + RP.SecondInt.Value() + ']');
    end;

    [RequestPageHandler]
    procedure OneExtHandler(var RP: TestRequestPage "RXM One Ext Base")
    begin
        OneControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.SecondText.SetValue('two');
                    RP.SecondInt.SetValue(6);
                    OneControls(RP, 'second set');
                end;
            2:
                begin
                    RP.FirstText.SetValue('one');
                    RP.FirstInt.SetValue(4);
                    OneControls(RP, 'first set');
                    RP.SecondText.SetValue('two');
                    RP.SecondInt.SetValue(6);
                    OneControls(RP, 'second set');
                end;
            3:
                begin
                    RP.FirstText.SetValue('one');
                    RP.FirstInt.SetValue(4);
                    OneControls(RP, 'first set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OneExtHandler')]
    procedure OneExt_Run_SetFirstControl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 3;
        Report.Run(Report::"RXM One Ext Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: firsttext=[] secondtext=[] firstint=[0] secondint=[0];first set: firsttext=[one] secondtext=[one] firstint=[4] secondint=[4];base PreReport text=one int=4;ext PreReport text=one int=4;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OneExtHandler')]
    procedure OneExt_Run_SetSecondControl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXM One Ext Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: firsttext=[] secondtext=[] firstint=[0] secondint=[0];second set: firsttext=[two] secondtext=[two] firstint=[6] secondint=[6];base PreReport text=two int=6;ext PreReport text=two int=6;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OneExtHandler')]
    procedure OneExt_Run_SetFirstThenSecond()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXM One Ext Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: firsttext=[] secondtext=[] firstint=[0] secondint=[0];first set: firsttext=[one] secondtext=[one] firstint=[4] secondint=[4];second set: firsttext=[two] secondtext=[two] firstint=[6] secondint=[6];base PreReport text=two int=6;ext PreReport text=two int=6;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OneExtHandler')]
    procedure OneExt_RunRequestPage_SetFirstControl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 3;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM One Ext Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">one</Field><Field name="SharedInt">4</Field>');
        Observer.Expect('log', 'open: firsttext=[] secondtext=[] firstint=[0] secondint=[0];first set: firsttext=[one] secondtext=[one] firstint=[4] secondint=[4];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OneExtHandler')]
    procedure OneExt_RunRequestPage_SetSecondControl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM One Ext Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">two</Field><Field name="SharedInt">6</Field>');
        Observer.Expect('log', 'open: firsttext=[] secondtext=[] firstint=[0] secondint=[0];second set: firsttext=[two] secondtext=[two] firstint=[6] secondint=[6];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OneExtHandler')]
    procedure OneExt_RunRequestPage_SetFirstThenSecond()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM One Ext Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">two</Field><Field name="SharedInt">6</Field>');
        Observer.Expect('log', 'open: firsttext=[] secondtext=[] firstint=[0] secondint=[0];first set: firsttext=[one] secondtext=[one] firstint=[4] secondint=[4];second set: firsttext=[two] secondtext=[two] firstint=[6] secondint=[6];');
        Observer.Verify();
    end;

    // ---- value types ----

    local procedure TypeControls(var RP: TestRequestPage "RXM Types Base"; Name: Text)
    begin
        Log.Add(Name + ': dec=[' + RP.DecCtl.Value() + '] date=[' + RP.DateCtl.Value() + '] bool=[' + RP.BoolCtl.Value() + '] opt=[' + RP.OptCtl.Value() +
            '] enum=[' + RP.EnumCtl.Value() + '] code=[' + RP.CodeCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure TypesHandler(var RP: TestRequestPage "RXM Types Base")
    begin
        TypeControls(RP, 'open');
        if Step = 1 then begin
            RP.DecCtl.SetValue(12.5);
            RP.DateCtl.SetValue(DMY2Date(15, 3, 2026));
            RP.BoolCtl.SetValue(true);
            RP.OptCtl.SetValue('Gamma');
            RP.EnumCtl.SetValue('Beta');
            RP.CodeCtl.SetValue('abc');
            TypeControls(RP, 'set');
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_Run_AllSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXM Types Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: dec=[0.00] date=[] bool=[No] opt=[Alpha] enum=[Alpha] code=[];set: dec=[12.50] date=[3/15/2026] bool=[Yes] opt=[Gamma] enum=[Beta] code=[ABC];base PreReport dec=12.5 date=2026-03-15 bool=Yes opt=Gamma optno=2 enum=Beta code=ABC;ext PreReport dec=12.5 date=2026-03-15 bool=Yes opt=Gamma enum=Beta code=ABC;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_Run_NothingSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Report.Run(Report::"RXM Types Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: dec=[0.00] date=[] bool=[No] opt=[Alpha] enum=[Alpha] code=[];base PreReport dec=0 date= bool=No opt=Alpha optno=0 enum=Alpha code=;ext PreReport dec=0 date= bool=No opt=Alpha enum=Alpha code=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_RunRequestPage_AllSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM Types Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="NoDec">12.5</Field><Field name="NoDate">2026-03-15</Field><Field name="NoBool">true</Field><Field name="NoOpt">2</Field><Field name="NoEnum">1</Field><Field name="NoCode">ABC</Field>');
        Observer.Expect('log', 'open: dec=[0.00] date=[] bool=[No] opt=[Alpha] enum=[Alpha] code=[];set: dec=[12.50] date=[3/15/2026] bool=[Yes] opt=[Gamma] enum=[Beta] code=[ABC];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Types_RunRequestPage_NothingSet()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 0;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM Types Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="NoDec">0</Field><Field name="NoDate" /><Field name="NoBool">false</Field><Field name="NoOpt">0</Field><Field name="NoEnum">0</Field><Field name="NoCode" />');
        Observer.Expect('log', 'open: dec=[0.00] date=[] bool=[No] opt=[Alpha] enum=[Alpha] code=[];');
        Observer.Verify();
    end;

    // ---- SaveValues = true, OK close, then the next run ----

    local procedure SavedControls(var RP: TestRequestPage "RXM Saved Base"; Name: Text)
    begin
        Log.Add(Name + ': base=[' + RP.BaseCtl.Value() + '] text=[' + RP.SavText.Value() + '] int=[' + RP.SavInt.Value() + ']');
    end;

    [RequestPageHandler]
    procedure SavedHandler(var RP: TestRequestPage "RXM Saved Base")
    begin
        SavedControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.BaseCtl.SetValue(3);
                    RP.SavText.SetValue('kept');
                    RP.SavInt.SetValue(7);
                    RP.OK().Invoke();
                end;
            2:
                RP.OK().Invoke();
            3:
                RP.Cancel().Invoke();
        end;
    end;

    [Test]
    [HandlerFunctions('SavedHandler')]
    procedure Saved_Run_OkThenNextRunAndRunRequestPage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXM Saved Base");
        Observer.Observe('first', Log.Take());
        Step := 3;
        Report.Run(Report::"RXM Saved Base");
        Observer.Observe('second cancel', Log.Take());
        Step := 2;
        Report.Run(Report::"RXM Saved Base");
        Observer.Observe('third ok', Log.Take());
        Step := 2;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM Saved Base")));
        Observer.Observe('runrequestpage', Log.Take());
        Observer.Expect('first', 'open: base=[0] text=[] int=[0];base PreReport base=3 text=kept int=7;ext PreReport text=kept int=7;');
        Observer.Expect('second cancel', 'open: base=[3] text=[kept] int=[7];');
        Observer.Expect('third ok', 'open: base=[3] text=[kept] int=[7];base PreReport base=3 text=kept int=7;ext PreReport text=kept int=7;');
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SavedText" /><Field name="SavedInt">0</Field>');
        Observer.Expect('runrequestpage', 'open: base=[0] text=[] int=[0];');
        Observer.Verify();
    end;
    // ---- which of two or three extension controls on one variable writes it: id order, declaration order, page position ----

    local procedure TwoRevControls(var RP: TestRequestPage "RXM TwoRev Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + ']' + ' loctl=[' + RP.LoCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure TwoRevHandler(var RP: TestRequestPage "RXM TwoRev Base")
    begin
        TwoRevControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    TwoRevControls(RP, 'hictl set');
                end;
            2:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    TwoRevControls(RP, 'loctl set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('TwoRevHandler')]
    procedure TwoRev_Run_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXM TwoRev Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];base PreReport text=;lo 92754 PreReport text=;hi 92755 PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoRevHandler')]
    procedure TwoRev_RunRequestPage_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM TwoRev Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoRevHandler')]
    procedure TwoRev_Run_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXM TwoRev Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;lo 92754 PreReport text=vloctl;hi 92755 PreReport text=vloctl;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoRevHandler')]
    procedure TwoRev_RunRequestPage_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM TwoRev Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vloctl</Field>');
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];');
        Observer.Verify();
    end;

    local procedure TwoPosControls(var RP: TestRequestPage "RXM TwoPos Base"; Name: Text)
    begin
        Log.Add(Name + ': hictl=[' + RP.HiCtl.Value() + ']' + ' loctl=[' + RP.LoCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure TwoPosHandler(var RP: TestRequestPage "RXM TwoPos Base")
    begin
        TwoPosControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.HiCtl.SetValue('vhictl');
                    TwoPosControls(RP, 'hictl set');
                end;
            2:
                begin
                    RP.LoCtl.SetValue('vloctl');
                    TwoPosControls(RP, 'loctl set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('TwoPosHandler')]
    procedure TwoPos_Run_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXM TwoPos Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];base PreReport text=;lo 92757 PreReport text=;hi 92758 PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoPosHandler')]
    procedure TwoPos_RunRequestPage_SetHiCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM TwoPos Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: hictl=[] loctl=[];hictl set: hictl=[] loctl=[];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoPosHandler')]
    procedure TwoPos_Run_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXM TwoPos Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];base PreReport text=vloctl;lo 92757 PreReport text=vloctl;hi 92758 PreReport text=vloctl;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoPosHandler')]
    procedure TwoPos_RunRequestPage_SetLoCtl()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM TwoPos Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vloctl</Field>');
        Observer.Expect('log', 'open: hictl=[] loctl=[];loctl set: hictl=[vloctl] loctl=[vloctl];');
        Observer.Verify();
    end;

    local procedure ThreeControls(var RP: TestRequestPage "RXM Three Base"; Name: Text)
    begin
        Log.Add(Name + ': c1=[' + RP.C1.Value() + ']' + ' c2=[' + RP.C2.Value() + ']' + ' c3=[' + RP.C3.Value() + ']');
    end;

    [RequestPageHandler]
    procedure ThreeHandler(var RP: TestRequestPage "RXM Three Base")
    begin
        ThreeControls(RP, 'open');
        case Step of
            1:
                begin
                    RP.C1.SetValue('vc1');
                    ThreeControls(RP, 'c1 set');
                end;
            2:
                begin
                    RP.C2.SetValue('vc2');
                    ThreeControls(RP, 'c2 set');
                end;
            3:
                begin
                    RP.C3.SetValue('vc3');
                    ThreeControls(RP, 'c3 set');
                end;
        end;
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ThreeHandler')]
    procedure Three_Run_SetC1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Report.Run(Report::"RXM Three Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: c1=[] c2=[] c3=[];c1 set: c1=[vc1] c2=[vc1] c3=[vc1];base PreReport text=vc1;e1 92781 PreReport text=vc1;e2 92782 PreReport text=vc1;e3 92783 PreReport text=vc1;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ThreeHandler')]
    procedure Three_RunRequestPage_SetC1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 1;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM Three Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText">vc1</Field>');
        Observer.Expect('log', 'open: c1=[] c2=[] c3=[];c1 set: c1=[vc1] c2=[vc1] c3=[vc1];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ThreeHandler')]
    procedure Three_Run_SetC2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Report.Run(Report::"RXM Three Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: c1=[] c2=[] c3=[];c2 set: c1=[] c2=[] c3=[];base PreReport text=;e1 92781 PreReport text=;e2 92782 PreReport text=;e3 92783 PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ThreeHandler')]
    procedure Three_RunRequestPage_SetC2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 2;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM Three Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: c1=[] c2=[] c3=[];c2 set: c1=[] c2=[] c3=[];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ThreeHandler')]
    procedure Three_Run_SetC3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 3;
        Report.Run(Report::"RXM Three Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'open: c1=[] c2=[] c3=[];c3 set: c1=[] c2=[] c3=[];base PreReport text=;e1 92781 PreReport text=;e2 92782 PreReport text=;e3 92783 PreReport text=;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ThreeHandler')]
    procedure Three_RunRequestPage_SetC3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Reset();
        Start();
        Step := 3;
        Observer.Observe('options', Options(Report.RunRequestPage(Report::"RXM Three Base")));
        Observer.Observe('log', Log.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="SharedText" />');
        Observer.Expect('log', 'open: c1=[] c2=[] c3=[];c3 set: c1=[] c2=[] c3=[];');
        Observer.Verify();
    end;
}
