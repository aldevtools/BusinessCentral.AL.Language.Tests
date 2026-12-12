// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 92760 - 92779 (this file and ReportExtRequestPageTriggerOrderFiles*.al)
// Probe (runner PR 10269 review round 1, H4; al-runner issue 6924): the order of the request page triggers (OnOpenPage, OnClosePage,
//   OnBeforeValidate and OnAfterValidate of a modified base field) and of OnPreReport / OnPostReport when one, two or three report
//   extensions of the same app extend one report. Every extension has every trigger, so every report also shows two or three
//   OnAfterValidate triggers on one base field. The id order, the name order and the declaration order (file position, file) differ:
//   - "RXO One Base": one extension;
//   - "RXO Rev Base": two extensions in this file, the higher id declared first, name order = declaration order;
//   - "RXO RevN Base": two extensions in this file, the higher id declared first, name order = id order;
//   - "RXO Files Base": two extensions in two files (ReportExtRequestPageTriggerOrderFilesA.al with the higher id, ReportExtRequestPageTriggerOrderFilesB.al), name order = file order;
//   - "RXO Files2 Base": the same, name order = id order (ReportExtRequestPageTriggerOrderFiles2A.al has the higher id and the later name);
//   - "RXO Three Base": three extensions in this file, declared 92777, 92778, 92776; names: 92778 A, 92776 B, 92777 C.
// Log tags are "<name letter> <id>".
// Facts (local BC 27.5, 28.5 and 29.0, same values on all three): the extensions run in object id order (lowest first) for every trigger,
//   whatever the declaration order, file or name. OnOpenPage, OnClosePage, OnPreReport and OnPostReport: the base first, then the
//   extensions. A SetValue on the base field: every extension's OnBeforeValidate (id order), the base OnValidate, every extension's
//   OnAfterValidate (id order). OnInitReport of the base runs before the request page. Cancel: the same up to OnClosePage, no report triggers.
// BC versions: 27, 28, 29

codeunit 92761 "RXO Log"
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

// One extension.
report 92760 "RXO One Base"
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

                        trigger OnValidate()
                        begin
                            Log.Add('base OnValidate');
                        end;
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('base OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('base OnClosePage');
        end;
    }

    var
        BaseVal: Integer;
        Log: Codeunit "RXO Log";

    trigger OnInitReport()
    begin
        Log.Add('base OnInitReport');
    end;

    trigger OnPreReport()
    begin
        Log.Add('base OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base OnPostReport');
    end;
}

reportextension 92762 "RXO One E" extends "RXO One Base"
{
    requestpage
    {
        layout
        {
            modify(BaseCtl)
            {
                trigger OnBeforeValidate()
                begin
                    Log.Add('E 92762 OnBeforeValidate');
                end;

                trigger OnAfterValidate()
                begin
                    Log.Add('E 92762 OnAfterValidate');
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('E 92762 OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('E 92762 OnClosePage');
        end;
    }

    var
        Log: Codeunit "RXO Log";

    trigger OnPreReport()
    begin
        Log.Add('E 92762 OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('E 92762 OnPostReport');
    end;
}

// Two extensions, the higher id declared first; name order = declaration order.
report 92763 "RXO Rev Base"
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

                        trigger OnValidate()
                        begin
                            Log.Add('base OnValidate');
                        end;
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('base OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('base OnClosePage');
        end;
    }

    var
        BaseVal: Integer;
        Log: Codeunit "RXO Log";

    trigger OnInitReport()
    begin
        Log.Add('base OnInitReport');
    end;

    trigger OnPreReport()
    begin
        Log.Add('base OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base OnPostReport');
    end;
}

reportextension 92765 "RXO Rev A" extends "RXO Rev Base"
{
    requestpage
    {
        layout
        {
            modify(BaseCtl)
            {
                trigger OnBeforeValidate()
                begin
                    Log.Add('A 92765 OnBeforeValidate');
                end;

                trigger OnAfterValidate()
                begin
                    Log.Add('A 92765 OnAfterValidate');
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('A 92765 OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('A 92765 OnClosePage');
        end;
    }

    var
        Log: Codeunit "RXO Log";

    trigger OnPreReport()
    begin
        Log.Add('A 92765 OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('A 92765 OnPostReport');
    end;
}

reportextension 92764 "RXO Rev B" extends "RXO Rev Base"
{
    requestpage
    {
        layout
        {
            modify(BaseCtl)
            {
                trigger OnBeforeValidate()
                begin
                    Log.Add('B 92764 OnBeforeValidate');
                end;

                trigger OnAfterValidate()
                begin
                    Log.Add('B 92764 OnAfterValidate');
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('B 92764 OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('B 92764 OnClosePage');
        end;
    }

    var
        Log: Codeunit "RXO Log";

    trigger OnPreReport()
    begin
        Log.Add('B 92764 OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('B 92764 OnPostReport');
    end;
}

// Two extensions, the higher id declared first; name order = id order.
report 92766 "RXO RevN Base"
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

                        trigger OnValidate()
                        begin
                            Log.Add('base OnValidate');
                        end;
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('base OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('base OnClosePage');
        end;
    }

    var
        BaseVal: Integer;
        Log: Codeunit "RXO Log";

    trigger OnInitReport()
    begin
        Log.Add('base OnInitReport');
    end;

    trigger OnPreReport()
    begin
        Log.Add('base OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base OnPostReport');
    end;
}

reportextension 92768 "RXO RevN B" extends "RXO RevN Base"
{
    requestpage
    {
        layout
        {
            modify(BaseCtl)
            {
                trigger OnBeforeValidate()
                begin
                    Log.Add('B 92768 OnBeforeValidate');
                end;

                trigger OnAfterValidate()
                begin
                    Log.Add('B 92768 OnAfterValidate');
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('B 92768 OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('B 92768 OnClosePage');
        end;
    }

    var
        Log: Codeunit "RXO Log";

    trigger OnPreReport()
    begin
        Log.Add('B 92768 OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('B 92768 OnPostReport');
    end;
}

reportextension 92767 "RXO RevN A" extends "RXO RevN Base"
{
    requestpage
    {
        layout
        {
            modify(BaseCtl)
            {
                trigger OnBeforeValidate()
                begin
                    Log.Add('A 92767 OnBeforeValidate');
                end;

                trigger OnAfterValidate()
                begin
                    Log.Add('A 92767 OnAfterValidate');
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('A 92767 OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('A 92767 OnClosePage');
        end;
    }

    var
        Log: Codeunit "RXO Log";

    trigger OnPreReport()
    begin
        Log.Add('A 92767 OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('A 92767 OnPostReport');
    end;
}

// Two extensions in two files: ReportExtRequestPageTriggerOrderFilesA.al (92771, name A) and ReportExtRequestPageTriggerOrderFilesB.al (92770, name B).
report 92769 "RXO Files Base"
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

                        trigger OnValidate()
                        begin
                            Log.Add('base OnValidate');
                        end;
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('base OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('base OnClosePage');
        end;
    }

    var
        BaseVal: Integer;
        Log: Codeunit "RXO Log";

    trigger OnInitReport()
    begin
        Log.Add('base OnInitReport');
    end;

    trigger OnPreReport()
    begin
        Log.Add('base OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base OnPostReport');
    end;
}

// Two extensions in two files: ReportExtRequestPageTriggerOrderFiles2A.al (92774, name B) and ReportExtRequestPageTriggerOrderFiles2B.al (92773, name A).
report 92772 "RXO Files2 Base"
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

                        trigger OnValidate()
                        begin
                            Log.Add('base OnValidate');
                        end;
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('base OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('base OnClosePage');
        end;
    }

    var
        BaseVal: Integer;
        Log: Codeunit "RXO Log";

    trigger OnInitReport()
    begin
        Log.Add('base OnInitReport');
    end;

    trigger OnPreReport()
    begin
        Log.Add('base OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base OnPostReport');
    end;
}

// Three extensions, declared 92777, 92778, 92776.
report 92775 "RXO Three Base"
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

                        trigger OnValidate()
                        begin
                            Log.Add('base OnValidate');
                        end;
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('base OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('base OnClosePage');
        end;
    }

    var
        BaseVal: Integer;
        Log: Codeunit "RXO Log";

    trigger OnInitReport()
    begin
        Log.Add('base OnInitReport');
    end;

    trigger OnPreReport()
    begin
        Log.Add('base OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('base OnPostReport');
    end;
}

reportextension 92777 "RXO Three C" extends "RXO Three Base"
{
    requestpage
    {
        layout
        {
            modify(BaseCtl)
            {
                trigger OnBeforeValidate()
                begin
                    Log.Add('C 92777 OnBeforeValidate');
                end;

                trigger OnAfterValidate()
                begin
                    Log.Add('C 92777 OnAfterValidate');
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('C 92777 OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('C 92777 OnClosePage');
        end;
    }

    var
        Log: Codeunit "RXO Log";

    trigger OnPreReport()
    begin
        Log.Add('C 92777 OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('C 92777 OnPostReport');
    end;
}

reportextension 92778 "RXO Three A" extends "RXO Three Base"
{
    requestpage
    {
        layout
        {
            modify(BaseCtl)
            {
                trigger OnBeforeValidate()
                begin
                    Log.Add('A 92778 OnBeforeValidate');
                end;

                trigger OnAfterValidate()
                begin
                    Log.Add('A 92778 OnAfterValidate');
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('A 92778 OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('A 92778 OnClosePage');
        end;
    }

    var
        Log: Codeunit "RXO Log";

    trigger OnPreReport()
    begin
        Log.Add('A 92778 OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('A 92778 OnPostReport');
    end;
}

reportextension 92776 "RXO Three B" extends "RXO Three Base"
{
    requestpage
    {
        layout
        {
            modify(BaseCtl)
            {
                trigger OnBeforeValidate()
                begin
                    Log.Add('B 92776 OnBeforeValidate');
                end;

                trigger OnAfterValidate()
                begin
                    Log.Add('B 92776 OnAfterValidate');
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('B 92776 OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('B 92776 OnClosePage');
        end;
    }

    var
        Log: Codeunit "RXO Log";

    trigger OnPreReport()
    begin
        Log.Add('B 92776 OnPreReport');
    end;

    trigger OnPostReport()
    begin
        Log.Add('B 92776 OnPostReport');
    end;
}

codeunit 92779 "RXO Order Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RXO Log";
        Cancel: Boolean;

    [Test]
    [HandlerFunctions('OneHandler')]
    procedure One_Run_SetBaseFieldThenOk()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Take();
        Cancel := false;
        Report.Run(Report::"RXO One Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'base OnInitReport;base OnOpenPage;E 92762 OnOpenPage;handler set;E 92762 OnBeforeValidate;base OnValidate;E 92762 OnAfterValidate;handler close;base OnClosePage;E 92762 OnClosePage;base OnPreReport;E 92762 OnPreReport;base OnPostReport;E 92762 OnPostReport;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OneHandler(var RP: TestRequestPage "RXO One Base")
    begin
        Log.Add('handler set');
        RP.BaseCtl.SetValue(5);
        Log.Add('handler close');
        if Cancel then
            RP.Cancel().Invoke()
        else
            RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('RevHandler')]
    procedure Rev_Run_SetBaseFieldThenOk()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Take();
        Cancel := false;
        Report.Run(Report::"RXO Rev Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'base OnInitReport;base OnOpenPage;B 92764 OnOpenPage;A 92765 OnOpenPage;handler set;B 92764 OnBeforeValidate;A 92765 OnBeforeValidate;base OnValidate;B 92764 OnAfterValidate;A 92765 OnAfterValidate;handler close;base OnClosePage;B 92764 OnClosePage;A 92765 OnClosePage;base OnPreReport;B 92764 OnPreReport;A 92765 OnPreReport;base OnPostReport;B 92764 OnPostReport;A 92765 OnPostReport;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure RevHandler(var RP: TestRequestPage "RXO Rev Base")
    begin
        Log.Add('handler set');
        RP.BaseCtl.SetValue(5);
        Log.Add('handler close');
        if Cancel then
            RP.Cancel().Invoke()
        else
            RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('RevNHandler')]
    procedure RevN_Run_SetBaseFieldThenOk()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Take();
        Cancel := false;
        Report.Run(Report::"RXO RevN Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'base OnInitReport;base OnOpenPage;A 92767 OnOpenPage;B 92768 OnOpenPage;handler set;A 92767 OnBeforeValidate;B 92768 OnBeforeValidate;base OnValidate;A 92767 OnAfterValidate;B 92768 OnAfterValidate;handler close;base OnClosePage;A 92767 OnClosePage;B 92768 OnClosePage;base OnPreReport;A 92767 OnPreReport;B 92768 OnPreReport;base OnPostReport;A 92767 OnPostReport;B 92768 OnPostReport;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure RevNHandler(var RP: TestRequestPage "RXO RevN Base")
    begin
        Log.Add('handler set');
        RP.BaseCtl.SetValue(5);
        Log.Add('handler close');
        if Cancel then
            RP.Cancel().Invoke()
        else
            RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('FilesHandler')]
    procedure Files_Run_SetBaseFieldThenOk()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Take();
        Cancel := false;
        Report.Run(Report::"RXO Files Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'base OnInitReport;base OnOpenPage;B 92770 OnOpenPage;A 92771 OnOpenPage;handler set;B 92770 OnBeforeValidate;A 92771 OnBeforeValidate;base OnValidate;B 92770 OnAfterValidate;A 92771 OnAfterValidate;handler close;base OnClosePage;B 92770 OnClosePage;A 92771 OnClosePage;base OnPreReport;B 92770 OnPreReport;A 92771 OnPreReport;base OnPostReport;B 92770 OnPostReport;A 92771 OnPostReport;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure FilesHandler(var RP: TestRequestPage "RXO Files Base")
    begin
        Log.Add('handler set');
        RP.BaseCtl.SetValue(5);
        Log.Add('handler close');
        if Cancel then
            RP.Cancel().Invoke()
        else
            RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('Files2Handler')]
    procedure Files2_Run_SetBaseFieldThenOk()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Take();
        Cancel := false;
        Report.Run(Report::"RXO Files2 Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'base OnInitReport;base OnOpenPage;A 92773 OnOpenPage;B 92774 OnOpenPage;handler set;A 92773 OnBeforeValidate;B 92774 OnBeforeValidate;base OnValidate;A 92773 OnAfterValidate;B 92774 OnAfterValidate;handler close;base OnClosePage;A 92773 OnClosePage;B 92774 OnClosePage;base OnPreReport;A 92773 OnPreReport;B 92774 OnPreReport;base OnPostReport;A 92773 OnPostReport;B 92774 OnPostReport;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure Files2Handler(var RP: TestRequestPage "RXO Files2 Base")
    begin
        Log.Add('handler set');
        RP.BaseCtl.SetValue(5);
        Log.Add('handler close');
        if Cancel then
            RP.Cancel().Invoke()
        else
            RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ThreeHandler')]
    procedure Three_Run_SetBaseFieldThenOk()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Take();
        Cancel := false;
        Report.Run(Report::"RXO Three Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'base OnInitReport;base OnOpenPage;B 92776 OnOpenPage;C 92777 OnOpenPage;A 92778 OnOpenPage;handler set;B 92776 OnBeforeValidate;C 92777 OnBeforeValidate;A 92778 OnBeforeValidate;base OnValidate;B 92776 OnAfterValidate;C 92777 OnAfterValidate;A 92778 OnAfterValidate;handler close;base OnClosePage;B 92776 OnClosePage;C 92777 OnClosePage;A 92778 OnClosePage;base OnPreReport;B 92776 OnPreReport;C 92777 OnPreReport;A 92778 OnPreReport;base OnPostReport;B 92776 OnPostReport;C 92777 OnPostReport;A 92778 OnPostReport;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure ThreeHandler(var RP: TestRequestPage "RXO Three Base")
    begin
        Log.Add('handler set');
        RP.BaseCtl.SetValue(5);
        Log.Add('handler close');
        if Cancel then
            RP.Cancel().Invoke()
        else
            RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ThreeHandler')]
    procedure Three_Run_SetBaseFieldThenCancel()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Log.Take();
        Cancel := true;
        Report.Run(Report::"RXO Three Base");
        Observer.Observe('log', Log.Take());
        Observer.Expect('log', 'base OnInitReport;base OnOpenPage;B 92776 OnOpenPage;C 92777 OnOpenPage;A 92778 OnOpenPage;handler set;B 92776 OnBeforeValidate;C 92777 OnBeforeValidate;A 92778 OnBeforeValidate;base OnValidate;B 92776 OnAfterValidate;C 92777 OnAfterValidate;A 92778 OnAfterValidate;handler close;base OnClosePage;B 92776 OnClosePage;C 92777 OnClosePage;A 92778 OnClosePage;');
        Observer.Verify();
    end;
}
