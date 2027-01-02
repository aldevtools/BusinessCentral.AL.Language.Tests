//sub:reportext
// Request page of a report extension (docs/probes-needed.md md:15 and md:223).
// Base report "W3 RpExt Base" has one request page control on a protected variable. Two report extensions add controls (addlast, addafter,
// addfirst, addbefore), modify the caption of the base control, bind a control to a protected variable of the base that the base page does not show,
// bind a control to a variable of the extension, and declare OnOpenPage / OnClosePage of their request pages.

report 67705 "W3 RpExt Base"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "W3 Row")
        {
            trigger OnPreDataItem()
            begin
                ExtLog.Add('base PreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                ExtLog.Add('base Row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Main)
                {
                    field(MainCtl; MainVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Main control';
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            ExtLog.Add('base OnOpenPage main=' + Format(MainVal));
        end;

        trigger OnClosePage()
        begin
            ExtLog.Add('base OnClosePage main=' + Format(MainVal));
        end;
    }

    protected var
        MainVal: Integer;
        HiddenText: Text[30];

    var
        ExtLog: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        ExtLog.Add('base PreReport main=' + Format(MainVal) + ' hidden=' + HiddenText);
    end;

    trigger OnPostReport()
    begin
        ExtLog.Add('base PostReport');
    end;
}

reportextension 67706 "W3 RpExt Ext1" extends "W3 RpExt Base"
{
    requestpage
    {
        layout
        {
            addlast(Main)
            {
                field(ExtHidden; HiddenText)
                {
                    ApplicationArea = All;
                    Caption = 'Ext hidden';
                }
                field(ExtOwn; OwnVal)
                {
                    ApplicationArea = All;
                    Caption = 'Ext own';
                }
            }
            addafter(MainCtl)
            {
                field(ExtAfterMain; MainVal)
                {
                    ApplicationArea = All;
                    Caption = 'Ext after main';
                }
            }
            modify(MainCtl)
            {
                Caption = 'Main by ext1';
            }
        }

        trigger OnOpenPage()
        begin
            ExtLog.Add('ext1 OnOpenPage own=' + Format(OwnVal) + ' main=' + Format(MainVal));
        end;

        trigger OnClosePage()
        begin
            ExtLog.Add('ext1 OnClosePage own=' + Format(OwnVal));
        end;
    }

    var
        OwnVal: Integer;
        ExtLog: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        ExtLog.Add('ext1 PreReport own=' + Format(OwnVal) + ' main=' + Format(MainVal) + ' hidden=' + HiddenText);
    end;
}

reportextension 67707 "W3 RpExt Ext2" extends "W3 RpExt Base"
{
    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(Ext2Group)
                {
                    Caption = 'Ext2 group';

                    field(Ext2First; Own2)
                    {
                        ApplicationArea = All;
                        Caption = 'Ext2 first';
                    }
                }
            }
            addbefore(MainCtl)
            {
                field(Ext2Before; MainVal)
                {
                    ApplicationArea = All;
                    Caption = 'Ext2 before main';
                }
            }
            modify(MainCtl)
            {
                Caption = 'Main by ext2';
            }
        }

        trigger OnOpenPage()
        begin
            ExtLog.Add('ext2 OnOpenPage own2=' + Format(Own2));
        end;

        trigger OnClosePage()
        begin
            ExtLog.Add('ext2 OnClosePage own2=' + Format(Own2));
        end;
    }

    var
        Own2: Integer;
        ExtLog: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        ExtLog.Add('ext2 PreReport own2=' + Format(Own2));
    end;
}

codeunit 67708 "W3 RpExt Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        ExtLog: Codeunit "SH Trace";
        Dataset: Codeunit "W3 Dataset";

    local procedure Seed()
    var
        Row: Record "W3 Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Row.Id := 2;
        Row.Insert();
        Commit();
        ExtLog.Take();
    end;

    // md:15 and md:223. Run with the extension controls: names, captions, values, which variables they reach, trigger order.
    [Test]
    [HandlerFunctions('SetAllHandler')]
    procedure Run_ExtensionControls_ReachTheVariablesAndTheRunIsUnchanged()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ExtLog.Reset();
        Seed();
        Report.Run(Report::"W3 RpExt Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base OnOpenPage main=0;ext1 OnOpenPage own=0 main=0;ext2 OnOpenPage own2=0;caption main=Main by ext2;start hidden=[] after=[0] before=[0];after main=5: ext after=[5] ext2 before=[5];after ext after=6: main=[5] ext2 before=[5];set done hidden=[abc] own=[7] first=[9];base OnClosePage main=5;ext1 OnClosePage own=7;ext2 OnClosePage own2=9;base PreReport main=5 hidden=abc;ext1 PreReport own=7 main=5 hidden=abc;ext2 PreReport own2=9;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure SetAllHandler(var RP: TestRequestPage "W3 RpExt Base")
    begin
        ExtLog.Add('caption main=' + RP.MainCtl.Caption());
        ExtLog.Add('start hidden=[' + RP.ExtHidden.Value() + '] after=[' + RP.ExtAfterMain.Value() + '] before=[' + RP.Ext2Before.Value() + ']');
        RP.ExtHidden.SetValue('abc');
        RP.MainCtl.SetValue(5);
        ExtLog.Add('after main=5: ext after=[' + RP.ExtAfterMain.Value() + '] ext2 before=[' + RP.Ext2Before.Value() + ']');
        RP.ExtAfterMain.SetValue(6);
        ExtLog.Add('after ext after=6: main=[' + RP.MainCtl.Value() + '] ext2 before=[' + RP.Ext2Before.Value() + ']');
        RP.ExtOwn.SetValue(7);
        RP.Ext2First.SetValue(9);
        ExtLog.Add('set done hidden=[' + RP.ExtHidden.Value() + '] own=[' + RP.ExtOwn.Value() + '] first=[' + RP.Ext2First.Value() + ']');
        RP.OK().Invoke();
    end;

    // md:223: Cancel leaves only the request page triggers.
    [Test]
    [HandlerFunctions('CancelHandler')]
    procedure Run_Cancel_OnlyTheRequestPageTriggersRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ExtLog.Reset();
        Seed();
        Report.Run(Report::"W3 RpExt Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base OnOpenPage main=0;ext1 OnOpenPage own=0 main=0;ext2 OnOpenPage own2=0;base OnClosePage main=0;ext1 OnClosePage own=3;ext2 OnClosePage own2=0;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure CancelHandler(var RP: TestRequestPage "W3 RpExt Base")
    begin
        RP.ExtOwn.SetValue(3);
        RP.Cancel().Invoke();
    end;

    // md:15: the parameters text names the extension controls by control name; where the values of the shared variable and of the extension variable go.
    [Test]
    [HandlerFunctions('SetAllHandler')]
    procedure RunRequestPage_ParametersText_ListsExtensionControls()
    var
        Observer: Codeunit "Probe Observer";
        Parameters: Text;
    begin
        ExtLog.Reset();
        Seed();
        Parameters := Report.RunRequestPage(Report::"W3 RpExt Base");
        Observer.Observe('options', Dataset.Between(Parameters, '<Options>', '</Options>'));
        Observer.Observe('dataitems', Dataset.Between(Parameters, '<DataItems>', '</DataItems>'));
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('options', '<Field name="MainVal">5</Field><Field name="HiddenText">abc</Field><Field name="OwnVal">7</Field><Field name="Own2">9</Field>');
        Observer.Expect('dataitems', '<DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem>');
        Observer.Expect('log', 'base OnOpenPage main=0;ext1 OnOpenPage own=0 main=0;ext2 OnOpenPage own2=0;caption main=Main by ext2;start hidden=[] after=[0] before=[0];after main=5: ext after=[5] ext2 before=[5];after ext after=6: main=[5] ext2 before=[5];set done hidden=[abc] own=[7] first=[9];base OnClosePage main=5;ext1 OnClosePage own=7;ext2 OnClosePage own2=9;');
        Observer.Verify();
    end;

    // md:15 and md:219: a hand written parameters text sets extension controls (control names), the base control and a data item view.
    [Test]
    [HandlerFunctions('ReadHandler')]
    procedure RunRequestPage_SeededWithExtensionControlValues()
    var
        Observer: Codeunit "Probe Observer";
        Seed: Text;
        Parameters: Text;
    begin
        ExtLog.Reset();
        Seed();
        Seed := '<?xml version="1.0" standalone="yes"?><ReportParameters name="W3 RpExt Base" id="' + Format(Report::"W3 RpExt Base") +
            '"><Options><Field name="ExtHidden">zzz</Field><Field name="MainCtl">3</Field><Field name="ExtOwn">4</Field></Options>' +
            '<DataItems><DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(2))</DataItem></DataItems></ReportParameters>';
        Parameters := Report.RunRequestPage(Report::"W3 RpExt Base", Seed);
        Observer.Observe('log', ExtLog.Take());
        Observer.Observe('options', Dataset.Between(Parameters, '<Options>', '</Options>'));
        Observer.Observe('dataitems', Dataset.Between(Parameters, '<DataItems>', '</DataItems>'));
        Observer.Expect('log', 'base OnOpenPage main=0;ext1 OnOpenPage own=0 main=0;ext2 OnOpenPage own2=0;handler hidden=[] main=[0] after=[0] own=[0] first=[0];handler view=[2];base OnClosePage main=0;ext1 OnClosePage own=0;ext2 OnClosePage own2=0;');
        Observer.Expect('options', '<Field name="MainVal">0</Field><Field name="HiddenText" /><Field name="OwnVal">0</Field><Field name="Own2">0</Field>');
        Observer.Expect('dataitems', '<DataItem name="Row">VERSION(1) SORTING(Field1) WHERE(Field1=1(2))</DataItem>');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure ReadHandler(var RP: TestRequestPage "W3 RpExt Base")
    begin
        ExtLog.Add('handler hidden=[' + RP.ExtHidden.Value() + '] main=[' + RP.MainCtl.Value() + '] after=[' + RP.ExtAfterMain.Value() + '] own=[' + RP.ExtOwn.Value() + '] first=[' + RP.Ext2First.Value() + ']');
        ExtLog.Add('handler view=[' + RP.Row.GetFilter(Id) + ']');
        RP.OK().Invoke();
    end;

    // Al-runner issue 6924 item 2.15: a reportextension that changes the run (it has OnPreReport) adds request page fields bound to a
    // protected variable of the base (ExtBaseCtl on BaseVal, next to the base's own BaseCtl), to a field of the base's data item
    // (ExtRowCtl on BindRow.Name) and to its own variable (ExtOwnCtl on OwnVal). Objects: report 95360, reportextension 95361 below.
    local procedure BindSeed()
    var
        Row: Record "W3 Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'first';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'second';
        Row.Insert();
        Commit();
        ExtLog.Take();
    end;

    local procedure BindControls(var RP: TestRequestPage "RPT ExtBind Base"; Step: Text)
    begin
        ExtLog.Add(Step + ': base=[' + RP.BaseCtl.Value() + '] ext=[' + RP.ExtBaseCtl.Value() + '] row=[' + RP.ExtRowCtl.Value() + '] own=[' + RP.ExtOwnCtl.Value() + ']');
    end;

    // (a) Only the extension's control on the base variable is set.
    [Test]
    [HandlerFunctions('BindExtOnlyHandler')]
    procedure Bind_ExtControlOnBaseVariable_SetAlone_ReachesTheRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ExtLog.Reset();
        BindSeed();
        Report.Run(Report::"RPT ExtBind Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'open: base=[0] ext=[0] row=[] own=[0];ext=4: base=[0] ext=[0] row=[] own=[0];base OnClosePage base=0 row=;base PreReport base=0 row=;ext PreReport base=0 own=0 row=;base PreDataItem name=;base Row 1 first;base Row 2 second;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure BindExtOnlyHandler(var RP: TestRequestPage "RPT ExtBind Base")
    begin
        BindControls(RP, 'open');
        RP.ExtBaseCtl.SetValue(4);
        BindControls(RP, 'ext=4');
        RP.OK().Invoke();
    end;

    // (b) The extension's control first, then the base's own control on the same variable.
    [Test]
    [HandlerFunctions('BindExtThenBaseHandler')]
    procedure Bind_ExtControlThenBaseControl_SameVariable_ReachesTheRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ExtLog.Reset();
        BindSeed();
        Report.Run(Report::"RPT ExtBind Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'ext=4: base=[0] ext=[0] row=[] own=[0];base=8: base=[8] ext=[8] row=[] own=[0];base OnClosePage base=8 row=;base PreReport base=8 row=;ext PreReport base=8 own=0 row=;base PreDataItem name=;base Row 1 first;base Row 2 second;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure BindExtThenBaseHandler(var RP: TestRequestPage "RPT ExtBind Base")
    begin
        RP.ExtBaseCtl.SetValue(4);
        BindControls(RP, 'ext=4');
        RP.BaseCtl.SetValue(8);
        BindControls(RP, 'base=8');
        RP.OK().Invoke();
    end;

    // (b, reversed) The base's own control first, then the extension's control on the same variable.
    [Test]
    [HandlerFunctions('BindBaseThenExtHandler')]
    procedure Bind_BaseControlThenExtControl_SameVariable_ReachesTheRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ExtLog.Reset();
        BindSeed();
        Report.Run(Report::"RPT ExtBind Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base=8: base=[8] ext=[8] row=[] own=[0];ext=4: base=[8] ext=[8] row=[] own=[0];base OnClosePage base=8 row=;base PreReport base=8 row=;ext PreReport base=8 own=0 row=;base PreDataItem name=;base Row 1 first;base Row 2 second;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure BindBaseThenExtHandler(var RP: TestRequestPage "RPT ExtBind Base")
    begin
        RP.BaseCtl.SetValue(8);
        BindControls(RP, 'base=8');
        RP.ExtBaseCtl.SetValue(4);
        BindControls(RP, 'ext=4');
        RP.OK().Invoke();
    end;

    // (c) The extension's control on a field of the base's data item.
    [Test]
    [HandlerFunctions('BindRowFieldHandler')]
    procedure Bind_ExtControlOnDataItemField_ReachesTheRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ExtLog.Reset();
        BindSeed();
        Report.Run(Report::"RPT ExtBind Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'row=typed: base=[0] ext=[0] row=[typed] own=[0];base OnClosePage base=0 row=typed;base PreReport base=0 row=typed;ext PreReport base=0 own=0 row=typed;base PreDataItem name=typed;base Row 1 first;base Row 2 second;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure BindRowFieldHandler(var RP: TestRequestPage "RPT ExtBind Base")
    begin
        RP.ExtRowCtl.SetValue('typed');
        BindControls(RP, 'row=typed');
        RP.OK().Invoke();
    end;

    // (d) The extension's control on its own variable.
    [Test]
    [HandlerFunctions('BindOwnHandler')]
    procedure Bind_ExtControlOnOwnVariable_ReachesTheRun()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ExtLog.Reset();
        BindSeed();
        Report.Run(Report::"RPT ExtBind Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'own=7: base=[0] ext=[0] row=[] own=[7];base OnClosePage base=0 row=;base PreReport base=0 row=;ext PreReport base=0 own=7 row=;base PreDataItem name=;base Row 1 first;base Row 2 second;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure BindOwnHandler(var RP: TestRequestPage "RPT ExtBind Base")
    begin
        RP.ExtOwnCtl.SetValue(7);
        BindControls(RP, 'own=7');
        RP.OK().Invoke();
    end;

    // All four controls set, read back as the parameters text of RunRequestPage: which names the values are stored under.
    [Test]
    [HandlerFunctions('BindAllHandler')]
    procedure Bind_RunRequestPage_ParametersText_AllBindings()
    var
        Observer: Codeunit "Probe Observer";
        Parameters: Text;
    begin
        ExtLog.Reset();
        BindSeed();
        Parameters := Report.RunRequestPage(Report::"RPT ExtBind Base");
        Observer.Observe('options', Dataset.Between(Parameters, '<Options>', '</Options>'));
        Observer.Observe('dataitems', Dataset.Between(Parameters, '<DataItems>', '</DataItems>'));
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="BindRow.Name">typed</Field><Field name="OwnVal">7</Field>');
        Observer.Expect('dataitems', '<DataItem name="BindRow">VERSION(1) SORTING(Field1)</DataItem>');
        Observer.Expect('log', 'all set: base=[0] ext=[0] row=[typed] own=[7];base OnClosePage base=0 row=typed;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure BindAllHandler(var RP: TestRequestPage "RPT ExtBind Base")
    begin
        RP.ExtBaseCtl.SetValue(4);
        RP.ExtRowCtl.SetValue('typed');
        RP.ExtOwnCtl.SetValue(7);
        BindControls(RP, 'all set');
        RP.OK().Invoke();
    end;
}

// local object: the request page of a reportextension that changes the run is what the tests above check (al-runner issue 6924 item 2.15).
report 95360 "RPT ExtBind Base"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(BindRow; "W3 Row")
        {
            trigger OnPreDataItem()
            begin
                ExtLog.Add('base PreDataItem name=' + BindRow.Name);
            end;

            trigger OnAfterGetRecord()
            begin
                ExtLog.Add('base Row ' + Format(BindRow.Id) + ' ' + BindRow.Name);
            end;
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

        trigger OnClosePage()
        begin
            ExtLog.Add('base OnClosePage base=' + Format(BaseVal) + ' row=' + BindRow.Name);
        end;
    }

    protected var
        BaseVal: Integer;

    var
        ExtLog: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        ExtLog.Add('base PreReport base=' + Format(BaseVal) + ' row=' + BindRow.Name);
    end;
}

// local object: see report 95360.
reportextension 95361 "RPT ExtBind Ext" extends "RPT ExtBind Base"
{
    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(ExtBaseCtl; BaseVal)
                {
                    ApplicationArea = All;
                    Caption = 'Ext on base variable';
                }
                field(ExtRowCtl; BindRow.Name)
                {
                    ApplicationArea = All;
                    Caption = 'Ext on data item field';
                }
                field(ExtOwnCtl; OwnVal)
                {
                    ApplicationArea = All;
                    Caption = 'Ext on own variable';
                }
            }
        }
    }

    var
        OwnVal: Integer;
        ExtLog: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        ExtLog.Add('ext PreReport base=' + Format(BaseVal) + ' own=' + Format(OwnVal) + ' row=' + BindRow.Name);
    end;
}

// ---- Extension controls on a variable with no base control, on a data item the extension adds, and on other source expressions (al-runner issue 6924, waldo) ----
// Base report 97040: request page control BaseCtl on BaseVal only; NoCtlVal and NoCtlText are protected variables with no base control.
// Extension 97041 adds controls: ExtNoCtl (NoCtlVal), ExtNoCtlText (NoCtlText), ExtItemCtl (ExtItem.Name, ExtItem is a data item the
// extension adds below BaseRow), ExtRowCtl (BaseRow.Name), ExtRecCtl (ExtRec.Name, a record variable of the extension), ExtOwnCtl (OwnVal).
// Facts (BC 29.0 on the corpus CI, then checked on the matrix): see the asserted values below. The values of all extension controls are written
//   to the parameters text under the variable names (BaseRow.Name, ExtItem.Name, ExtRec.Name), and Report.Execute reads them back by those names only.

report 97040 "LT W9 RpExt Base"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(BaseRow; "W3 Row")
        {
            trigger OnPreDataItem()
            begin
                ExtLog.Add('base PreDataItem name=' + BaseRow.Name);
            end;

            trigger OnAfterGetRecord()
            begin
                ExtLog.Add('base Row ' + Format(BaseRow.Id));
            end;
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
        NoCtlVal: Integer;
        NoCtlText: Text[30];

    var
        ExtLog: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        ExtLog.Add('base PreReport base=' + Format(BaseVal) + ' noCtl=' + Format(NoCtlVal) + ' noCtlText=' + NoCtlText + ' row=' + BaseRow.Name);
    end;
}

reportextension 97041 "LT W9 RpExt Ext" extends "LT W9 RpExt Base"
{
    dataset
    {
        addlast(BaseRow)
        {
            dataitem(ExtItem; "W3 Row")
            {
                DataItemLink = Id = field(Id);

                trigger OnPreDataItem()
                begin
                    ExtLog.Add('ext PreDataItem name=' + ExtItem.Name);
                end;

                trigger OnAfterGetRecord()
                begin
                    ExtLog.Add('ext Item ' + Format(ExtItem.Id));
                end;
            }
        }
    }

    requestpage
    {
        layout
        {
            addlast(Opts)
            {
                field(ExtNoCtl; NoCtlVal)
                {
                    ApplicationArea = All;
                    Caption = 'Ext on variable without base control';
                }
                field(ExtNoCtlText; NoCtlText)
                {
                    ApplicationArea = All;
                    Caption = 'Ext on text variable without base control';
                }
                field(ExtItemCtl; ExtItem.Name)
                {
                    ApplicationArea = All;
                    Caption = 'Ext on added data item field';
                }
                field(ExtRowCtl; BaseRow.Name)
                {
                    ApplicationArea = All;
                    Caption = 'Ext on base data item field';
                }
                field(ExtRecCtl; ExtRec.Name)
                {
                    ApplicationArea = All;
                    Caption = 'Ext on record variable field';
                }
                field(ExtOwnCtl; OwnVal)
                {
                    ApplicationArea = All;
                    Caption = 'Ext on own variable';
                }
            }
        }
    }

    var
        OwnVal: Integer;
        ExtRec: Record "W3 Row";
        ExtLog: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        ExtLog.Add('ext PreReport own=' + Format(OwnVal) + ' rec=' + ExtRec.Name + ' item=' + ExtItem.Name);
    end;
}

codeunit 97042 "LT W9 RpExt Controls"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        ExtLog: Codeunit "SH Trace";
        Dataset: Codeunit "W3 Dataset";
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Row: Record "W3 Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'first';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'second';
        Row.Insert();
        Commit();
        ExtLog.Take();
    end;

    local procedure Controls(var RP: TestRequestPage "LT W9 RpExt Base"; Step: Text)
    begin
        ExtLog.Add(Step + ': base=[' + RP.BaseCtl.Value() + '] noCtl=[' + RP.ExtNoCtl.Value() + '] noCtlText=[' + RP.ExtNoCtlText.Value() + '] item=[' + RP.ExtItemCtl.Value() + '] row=[' + RP.ExtRowCtl.Value() + '] rec=[' + RP.ExtRecCtl.Value() + '] own=[' + RP.ExtOwnCtl.Value() + ']');
    end;

    local procedure ObserveParameters(Parameters: Text)
    begin
        Observer.Observe('options', Dataset.Between(Parameters, '<Options>', '</Options>'));
        Observer.Observe('dataitems', Dataset.Between(Parameters, '<DataItems>', '</DataItems>'));
        Observer.Observe('log', ExtLog.Take());
    end;

    // 1. Controls on variables the base page has no control for.
    [Test]
    [HandlerFunctions('NoCtlIntHandler')]
    procedure RunRequestPage_NoBaseControl_IntegerSet()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        ObserveParameters(Report.RunRequestPage(Report::"LT W9 RpExt Base"));
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="NoCtlVal">4</Field><Field name="NoCtlText" /><Field name="ExtItem.Name" /><Field name="BaseRow.Name" /><Field name="ExtRec.Name" /><Field name="OwnVal">0</Field>');
        Observer.Expect('dataitems', '<DataItem name="BaseRow">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ExtItem">VERSION(1) SORTING(Field1)</DataItem>');
        Observer.Expect('log', 'open: base=[0] noCtl=[0] noCtlText=[] item=[] row=[] rec=[] own=[0];noCtl=4: base=[0] noCtl=[4] noCtlText=[] item=[] row=[] rec=[] own=[0];');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure NoCtlIntHandler(var RP: TestRequestPage "LT W9 RpExt Base")
    begin
        Controls(RP, 'open');
        RP.ExtNoCtl.SetValue(4);
        Controls(RP, 'noCtl=4');
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('NoCtlBothHandler')]
    procedure RunRequestPage_NoBaseControl_IntegerAndTextSet()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        ObserveParameters(Report.RunRequestPage(Report::"LT W9 RpExt Base"));
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="NoCtlVal">4</Field><Field name="NoCtlText">abc</Field><Field name="ExtItem.Name" /><Field name="BaseRow.Name" /><Field name="ExtRec.Name" /><Field name="OwnVal">0</Field>');
        Observer.Expect('dataitems', '<DataItem name="BaseRow">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ExtItem">VERSION(1) SORTING(Field1)</DataItem>');
        Observer.Expect('log', 'both: base=[0] noCtl=[4] noCtlText=[abc] item=[] row=[] rec=[] own=[0];');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure NoCtlBothHandler(var RP: TestRequestPage "LT W9 RpExt Base")
    begin
        RP.ExtNoCtl.SetValue(4);
        RP.ExtNoCtlText.SetValue('abc');
        Controls(RP, 'both');
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OkOnlyHandler')]
    procedure RunRequestPage_NothingSet()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        ObserveParameters(Report.RunRequestPage(Report::"LT W9 RpExt Base"));
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="NoCtlVal">0</Field><Field name="NoCtlText" /><Field name="ExtItem.Name" /><Field name="BaseRow.Name" /><Field name="ExtRec.Name" /><Field name="OwnVal">0</Field>');
        Observer.Expect('dataitems', '<DataItem name="BaseRow">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ExtItem">VERSION(1) SORTING(Field1)</DataItem>');
        Observer.Expect('log', 'open: base=[0] noCtl=[0] noCtlText=[] item=[] row=[] rec=[] own=[0];');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OkOnlyHandler(var RP: TestRequestPage "LT W9 RpExt Base")
    begin
        Controls(RP, 'open');
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('NoCtlBothHandler')]
    procedure Run_NoBaseControl_ReachesTheRun()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        Report.Run(Report::"LT W9 RpExt Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'both: base=[0] noCtl=[4] noCtlText=[abc] item=[] row=[] rec=[] own=[0];base PreReport base=0 noCtl=4 noCtlText=abc row=;ext PreReport own=0 rec= item=;base PreDataItem name=;base Row 1;ext PreDataItem name=;ext Item 1;base Row 2;ext PreDataItem name=first;ext Item 2;');
        Observer.Verify();
    end;

    // 2. A control on a data item the extension adds.
    [Test]
    [HandlerFunctions('ItemHandler')]
    procedure RunRequestPage_ControlOnAddedDataItem()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        ObserveParameters(Report.RunRequestPage(Report::"LT W9 RpExt Base"));
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="NoCtlVal">0</Field><Field name="NoCtlText" /><Field name="ExtItem.Name">typed</Field><Field name="BaseRow.Name" /><Field name="ExtRec.Name" /><Field name="OwnVal">0</Field>');
        Observer.Expect('dataitems', '<DataItem name="BaseRow">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ExtItem">VERSION(1) SORTING(Field1)</DataItem>');
        Observer.Expect('log', 'open: base=[0] noCtl=[0] noCtlText=[] item=[] row=[] rec=[] own=[0];item=typed: base=[0] noCtl=[0] noCtlText=[] item=[typed] row=[] rec=[] own=[0];');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure ItemHandler(var RP: TestRequestPage "LT W9 RpExt Base")
    begin
        Controls(RP, 'open');
        RP.ExtItemCtl.SetValue('typed');
        Controls(RP, 'item=typed');
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('ItemHandler')]
    procedure Run_ControlOnAddedDataItem_ReachesTheRun()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        Report.Run(Report::"LT W9 RpExt Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'open: base=[0] noCtl=[0] noCtlText=[] item=[] row=[] rec=[] own=[0];item=typed: base=[0] noCtl=[0] noCtlText=[] item=[typed] row=[] rec=[] own=[0];base PreReport base=0 noCtl=0 noCtlText= row=;ext PreReport own=0 rec= item=typed;base PreDataItem name=;base Row 1;ext PreDataItem name=typed;ext Item 1;base Row 2;ext PreDataItem name=first;ext Item 2;');
        Observer.Verify();
    end;

    // 3. Source expressions other than a field of a data item or a plain variable: a field of a record variable of the extension.
    [Test]
    [HandlerFunctions('RecHandler')]
    procedure RunRequestPage_ControlOnRecordVariableField()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        ObserveParameters(Report.RunRequestPage(Report::"LT W9 RpExt Base"));
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="NoCtlVal">0</Field><Field name="NoCtlText" /><Field name="ExtItem.Name" /><Field name="BaseRow.Name">viaRow</Field><Field name="ExtRec.Name">viaRec</Field><Field name="OwnVal">7</Field>');
        Observer.Expect('dataitems', '<DataItem name="BaseRow">VERSION(1) SORTING(Field1)</DataItem><DataItem name="ExtItem">VERSION(1) SORTING(Field1)</DataItem>');
        Observer.Expect('log', 'rec: base=[0] noCtl=[0] noCtlText=[] item=[] row=[viaRow] rec=[viaRec] own=[7];');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure RecHandler(var RP: TestRequestPage "LT W9 RpExt Base")
    begin
        RP.ExtRecCtl.SetValue('viaRec');
        RP.ExtOwnCtl.SetValue(7);
        RP.ExtRowCtl.SetValue('viaRow');
        Controls(RP, 'rec');
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('RecHandler')]
    procedure Run_ControlOnRecordVariableField_ReachesTheRun()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        Report.Run(Report::"LT W9 RpExt Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'rec: base=[0] noCtl=[0] noCtlText=[] item=[] row=[viaRow] rec=[viaRec] own=[7];base PreReport base=0 noCtl=0 noCtlText= row=viaRow;ext PreReport own=7 rec=viaRec item=;base PreDataItem name=viaRow;base Row 1;ext PreDataItem name=;ext Item 1;base Row 2;ext PreDataItem name=first;ext Item 2;');
        Observer.Verify();
    end;

    // 4. The same controls set through a parameters text, by control name and by variable name (no request page handler: the page is not shown).
    local procedure ExecuteWith(Options: Text; Items: Text)
    var
        Parameters: Text;
    begin
        Seed();
        Parameters := '<?xml version="1.0" standalone="yes"?><ReportParameters name="LT W9 RpExt Base" id="' + Format(Report::"LT W9 RpExt Base") +
            '"><Options>' + Options + '</Options><DataItems>' + Items + '</DataItems></ReportParameters>';
        ClearLastError();
        Observer.Observe('ok', Format(TryExecute(Parameters)));
        Observer.ObserveError('execute');
        Observer.Observe('log', ExtLog.Take());
    end;

    [TryFunction]
    local procedure TryExecute(Parameters: Text)
    begin
        Report.Execute(Report::"LT W9 RpExt Base", Parameters);
    end;

    [Test]
    procedure Execute_ParametersText_ControlNames()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExecuteWith('<Field name="ExtNoCtl">4</Field><Field name="ExtNoCtlText">abc</Field><Field name="ExtItemCtl">typed</Field><Field name="ExtRowCtl">viaRow</Field><Field name="ExtRecCtl">viaRec</Field><Field name="ExtOwnCtl">7</Field>', '');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('execute|text', '');
        Observer.Expect('execute|code', '');
        Observer.Expect('log', 'base PreReport base=0 noCtl=0 noCtlText= row=;ext PreReport own=0 rec= item=;base PreDataItem name=;base Row 1;ext PreDataItem name=;ext Item 1;base Row 2;ext PreDataItem name=first;ext Item 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_ParametersText_VariableNames()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExecuteWith('<Field name="NoCtlVal">4</Field><Field name="NoCtlText">abc</Field><Field name="ExtItem.Name">typed</Field><Field name="BaseRow.Name">viaRow</Field><Field name="ExtRec.Name">viaRec</Field><Field name="OwnVal">7</Field>', '');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('execute|text', '');
        Observer.Expect('execute|code', '');
        Observer.Expect('log', 'base PreReport base=0 noCtl=4 noCtlText=abc row=viaRow;ext PreReport own=7 rec=viaRec item=typed;base PreDataItem name=viaRow;base Row 1;ext PreDataItem name=typed;ext Item 1;base Row 2;ext PreDataItem name=first;ext Item 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_ParametersText_DataItemFieldOnly_ByControlName()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExecuteWith('<Field name="ExtItemCtl">typed</Field>', '');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('execute|text', '');
        Observer.Expect('execute|code', '');
        Observer.Expect('log', 'base PreReport base=0 noCtl=0 noCtlText= row=;ext PreReport own=0 rec= item=;base PreDataItem name=;base Row 1;ext PreDataItem name=;ext Item 1;base Row 2;ext PreDataItem name=first;ext Item 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_ParametersText_DataItemFieldOnly_ByDataItemField()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExecuteWith('<Field name="ExtItem.Name">typed</Field>', '');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('execute|text', '');
        Observer.Expect('execute|code', '');
        Observer.Expect('log', 'base PreReport base=0 noCtl=0 noCtlText= row=;ext PreReport own=0 rec= item=typed;base PreDataItem name=;base Row 1;ext PreDataItem name=typed;ext Item 1;base Row 2;ext PreDataItem name=first;ext Item 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_ParametersText_BaseRowFieldOnly_ByControlName()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExecuteWith('<Field name="ExtRowCtl">viaRow</Field>', '');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('execute|text', '');
        Observer.Expect('execute|code', '');
        Observer.Expect('log', 'base PreReport base=0 noCtl=0 noCtlText= row=;ext PreReport own=0 rec= item=;base PreDataItem name=;base Row 1;ext PreDataItem name=;ext Item 1;base Row 2;ext PreDataItem name=first;ext Item 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_ParametersText_BaseRowFieldOnly_ByDataItemField()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExecuteWith('<Field name="BaseRow.Name">viaRow</Field>', '');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('execute|text', '');
        Observer.Expect('execute|code', '');
        Observer.Expect('log', 'base PreReport base=0 noCtl=0 noCtlText= row=viaRow;ext PreReport own=0 rec= item=;base PreDataItem name=viaRow;base Row 1;ext PreDataItem name=;ext Item 1;base Row 2;ext PreDataItem name=first;ext Item 2;');
        Observer.Verify();
    end;

    [Test]
    procedure SaveAs_ParametersText_DataItemFieldControl()
    var
        Xml: Text;
        Ok: Boolean;
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        Ok := Dataset.Save(Report::"LT W9 RpExt Base", '<?xml version="1.0" standalone="yes"?><ReportParameters name="LT W9 RpExt Base" id="' + Format(Report::"LT W9 RpExt Base") +
            '"><Options><Field name="ExtItemCtl">typed</Field><Field name="ExtRowCtl">viaRow</Field></Options><DataItems></DataItems></ReportParameters>', Xml);
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('saveas');
        Observer.Observe('xml', Xml);
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('ok', 'No');
        Observer.Expect('saveas|text', 'Report 97040 is a processing-only report. Output cannot be rendered and saved to a file.');
        Observer.Expect('saveas|code', 'ReportProcessingOnly');
        Observer.Expect('xml', '');
        Observer.Expect('log', '');
        Observer.Verify();
    end;
}

// Pinned (BC 29.0 observed; the other majors are checked by the CI matrix):
//  - Controls on the extension's own protected record (fields added by a table extension, plus a base table field) work like controls on
//    a base report variable: the values set in the handler reach the extension's procedure in OnPreReport and in OnBeforePreDataItem (Code fields are uppercased: z1 -> Z1).
//  - Cancel: the report does not run, nothing is logged. Defaults when nothing is set: false, 0, empty text.
//  - RunRequestPage writes each control as <Field name="Params.&quot;Per Zone&quot;"> (variable name, dot, field name; a name with a space is quoted,
//    Params.Factor and Params.Name are not); the base control is <Field name="BaseVal">. Empty text values are written as an empty element.
//  - Reading a parameters text: the quoted form "Params.&quot;Per Zone&quot;" seeds the control (and Report.Execute); the control name (PerZoneCtl) does not seed
//    anything; the unquoted form Params.Per Zone does not either; Params.Factor and Params.Name (no space, written unquoted) seed too.
//  - Report.Execute with a parameters text and no page succeeds, no error.
// ---- Extension request page controls on a field of the extension's OWN protected record variable (al-runner issue 6924, waldo) ----
// The record variable (Params) is declared in a protected var section of the reportextension. Its table is extended by the same app
// with the fields the controls show (tableextension 97201 adds Per Zone, Max Lines, Zone Text, Factor and Zone Code to table 97200).
// The base report 97202 has one control on its own variable. The extension's data item modification OnBeforePreDataItem calls an own
// procedure that reads the record variable; OnPreReport reads it too.
table 97200 "LT OR Pick Params"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[20]) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

tableextension 97201 "LT OR Pick Params Ext" extends "LT OR Pick Params"
{
    fields
    {
        field(97200; "Per Zone"; Boolean) { }
        field(97201; "Max Lines"; Integer) { }
        field(97202; "Zone Text"; Text[20]) { }
        field(97203; Factor; Decimal) { }
        field(97204; "Zone Code"; Code[10]) { }
    }
}

report 97202 "LT OR RpExt Base"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(BaseRow; "W3 Row")
        {
            trigger OnPreDataItem()
            begin
                ExtLog.Add('base PreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                ExtLog.Add('base Row ' + Format(BaseRow.Id));
            end;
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

    var
        ExtLog: Codeunit "SH Trace";
}

reportextension 97203 "LT OR RpExt Ext" extends "LT OR RpExt Base"
{
    dataset
    {
        modify(BaseRow)
        {
            trigger OnBeforePreDataItem()
            begin
                ReadParams('BeforePreDataItem');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(ExtOpts)
                {
                    field(PerZoneCtl; Params."Per Zone")
                    {
                        ApplicationArea = All;
                        Caption = 'Per zone';
                    }
                    field(MaxLinesCtl; Params."Max Lines")
                    {
                        ApplicationArea = All;
                        Caption = 'Max lines';
                    }
                    field(ZoneTextCtl; Params."Zone Text")
                    {
                        ApplicationArea = All;
                        Caption = 'Zone text';
                    }
                    field(FactorCtl; Params.Factor)
                    {
                        ApplicationArea = All;
                        Caption = 'Factor';
                    }
                    field(ZoneCodeCtl; Params."Zone Code")
                    {
                        ApplicationArea = All;
                        Caption = 'Zone code';
                    }
                    field(BaseNameCtl; Params.Name)
                    {
                        ApplicationArea = All;
                        Caption = 'Name from the base table';
                    }
                }
            }
        }
    }

    protected var
        Params: Record "LT OR Pick Params";

    var
        ExtLog: Codeunit "SH Trace";

    local procedure ReadParams(Where: Text)
    begin
        ExtLog.Add(Where + ' perZone=' + Format(Params."Per Zone") + ' maxLines=' + Format(Params."Max Lines") + ' zoneText=' + Params."Zone Text" +
            ' factor=' + Format(Params.Factor) + ' zoneCode=' + Params."Zone Code" + ' name=' + Params.Name + ' base=' + Format(BaseVal));
    end;

    trigger OnPreReport()
    begin
        ReadParams('PreReport');
    end;
}

codeunit 97205 "LT OR RpExt Own Record"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        ExtLog: Codeunit "SH Trace";
        Dataset: Codeunit "W3 Dataset";
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Row: Record "W3 Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'first';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'second';
        Row.Insert();
        Commit();
        ExtLog.Take();
    end;

    local procedure Controls(var RP: TestRequestPage "LT OR RpExt Base"; Step: Text)
    begin
        ExtLog.Add(Step + ': perZone=[' + RP.PerZoneCtl.Value() + '] maxLines=[' + RP.MaxLinesCtl.Value() + '] zoneText=[' + RP.ZoneTextCtl.Value() +
            '] factor=[' + RP.FactorCtl.Value() + '] zoneCode=[' + RP.ZoneCodeCtl.Value() + '] name=[' + RP.BaseNameCtl.Value() + '] base=[' + RP.BaseCtl.Value() + ']');
    end;

    local procedure ObserveParameters(Parameters: Text)
    begin
        Observer.Observe('options', Dataset.Between(Parameters, '<Options>', '</Options>'));
        Observer.Observe('dataitems', Dataset.Between(Parameters, '<DataItems>', '</DataItems>'));
        Observer.Observe('log', ExtLog.Take());
    end;

    // 1. Report.Run: the values set on the controls reach the extension's procedure in OnBeforePreDataItem and OnPreReport.
    [Test]
    [HandlerFunctions('SetAllHandler')]
    procedure Run_OwnRecordControls_ReachOnBeforePreDataItemAndPreReport()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        Report.Run(Report::"LT OR RpExt Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'open: perZone=[No] maxLines=[0] zoneText=[] factor=[0.00] zoneCode=[] name=[] base=[0];set: perZone=[Yes] maxLines=[12] zoneText=[north] factor=[2.50] zoneCode=[Z1] name=[named] base=[3];PreReport perZone=Yes maxLines=12 zoneText=north factor=2.5 zoneCode=Z1 name=named base=3;BeforePreDataItem perZone=Yes maxLines=12 zoneText=north factor=2.5 zoneCode=Z1 name=named base=3;base PreDataItem;base Row 1;base Row 2;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure SetAllHandler(var RP: TestRequestPage "LT OR RpExt Base")
    begin
        Controls(RP, 'open');
        RP.PerZoneCtl.SetValue(true);
        RP.MaxLinesCtl.SetValue(12);
        RP.ZoneTextCtl.SetValue('north');
        RP.FactorCtl.SetValue(2.5);
        RP.ZoneCodeCtl.SetValue('z1');
        RP.BaseNameCtl.SetValue('named');
        RP.BaseCtl.SetValue(3);
        Controls(RP, 'set');
        RP.OK().Invoke();
    end;

    // 2. Report.RunRequestPage: the parameters text names the controls by variable name and field name.
    [Test]
    [HandlerFunctions('SetAllHandler')]
    procedure RunRequestPage_OwnRecordControls_ParametersText()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        ObserveParameters(Report.RunRequestPage(Report::"LT OR RpExt Base"));
        Observer.Expect('options', '<Field name="BaseVal">3</Field><Field name="Params.&quot;Per Zone&quot;">true</Field><Field name="Params.&quot;Max Lines&quot;">12</Field><Field name="Params.&quot;Zone Text&quot;">north</Field><Field name="Params.Factor">2.5</Field><Field name="Params.&quot;Zone Code&quot;">Z1</Field><Field name="Params.Name">named</Field>');
        Observer.Expect('dataitems', '<DataItem name="BaseRow">VERSION(1) SORTING(Field1)</DataItem>');
        Observer.Expect('log', 'open: perZone=[No] maxLines=[0] zoneText=[] factor=[0.00] zoneCode=[] name=[] base=[0];set: perZone=[Yes] maxLines=[12] zoneText=[north] factor=[2.50] zoneCode=[Z1] name=[named] base=[3];');
        Observer.Verify();
    end;

    // 3. Nothing set: the defaults and the parameters text.
    [Test]
    [HandlerFunctions('OkOnlyHandler')]
    procedure RunRequestPage_OwnRecordControls_NothingSet()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        ObserveParameters(Report.RunRequestPage(Report::"LT OR RpExt Base"));
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="Params.&quot;Per Zone&quot;">false</Field><Field name="Params.&quot;Max Lines&quot;">0</Field><Field name="Params.&quot;Zone Text&quot;" /><Field name="Params.Factor">0</Field><Field name="Params.&quot;Zone Code&quot;" /><Field name="Params.Name" />');
        Observer.Expect('dataitems', '<DataItem name="BaseRow">VERSION(1) SORTING(Field1)</DataItem>');
        Observer.Expect('log', 'open: perZone=[No] maxLines=[0] zoneText=[] factor=[0.00] zoneCode=[] name=[] base=[0];');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OkOnlyHandler(var RP: TestRequestPage "LT OR RpExt Base")
    begin
        Controls(RP, 'open');
        RP.OK().Invoke();
    end;

    // 4. Cancel: the values set before Cancel do not reach the run.
    [Test]
    [HandlerFunctions('CancelHandler')]
    procedure Run_OwnRecordControls_Cancel()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        Report.Run(Report::"LT OR RpExt Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure CancelHandler(var RP: TestRequestPage "LT OR RpExt Base")
    begin
        RP.MaxLinesCtl.SetValue(5);
        RP.Cancel().Invoke();
    end;

    // 5. A parameters text read by a handler: controls get their value from the text, by control name and by variable name.
    [Test]
    [HandlerFunctions('OkOnlyHandler')]
    procedure RunRequestPage_SeededByControlName()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        ObserveParameters(Report.RunRequestPage(Report::"LT OR RpExt Base", ParametersText('<Field name="PerZoneCtl">1</Field><Field name="MaxLinesCtl">8</Field><Field name="ZoneTextCtl">abc</Field><Field name="FactorCtl">1.5</Field><Field name="ZoneCodeCtl">q</Field>')));
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="Params.&quot;Per Zone&quot;">false</Field><Field name="Params.&quot;Max Lines&quot;">0</Field><Field name="Params.&quot;Zone Text&quot;" /><Field name="Params.Factor">0</Field><Field name="Params.&quot;Zone Code&quot;" /><Field name="Params.Name" />');
        Observer.Expect('dataitems', '<DataItem name="BaseRow">VERSION(1) SORTING(Field1)</DataItem>');
        Observer.Expect('log', 'open: perZone=[No] maxLines=[0] zoneText=[] factor=[0.00] zoneCode=[] name=[] base=[0];');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OkOnlyHandler')]
    procedure RunRequestPage_SeededByVariableAndFieldName()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        ObserveParameters(Report.RunRequestPage(Report::"LT OR RpExt Base", ParametersText('<Field name="Params.Per Zone">1</Field><Field name="Params.Max Lines">8</Field><Field name="Params.Zone Text">abc</Field><Field name="Params.Factor">1.5</Field><Field name="Params.Zone Code">q</Field>')));
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="Params.&quot;Per Zone&quot;">false</Field><Field name="Params.&quot;Max Lines&quot;">0</Field><Field name="Params.&quot;Zone Text&quot;" /><Field name="Params.Factor">1.5</Field><Field name="Params.&quot;Zone Code&quot;" /><Field name="Params.Name" />');
        Observer.Expect('dataitems', '<DataItem name="BaseRow">VERSION(1) SORTING(Field1)</DataItem>');
        Observer.Expect('log', 'open: perZone=[No] maxLines=[0] zoneText=[] factor=[1.50] zoneCode=[] name=[] base=[0];');
        Observer.Verify();
    end;

    local procedure ParametersText(Options: Text): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters name="LT OR RpExt Base" id="' + Format(Report::"LT OR RpExt Base") +
            '"><Options>' + Options + '</Options><DataItems></DataItems></ReportParameters>');
    end;

    // 6. Report.Execute with a parameters text, no page: by control name and by variable name.
    local procedure ExecuteWith(Options: Text)
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryExecute(ParametersText(Options))));
        Observer.ObserveError('execute');
        Observer.Observe('log', ExtLog.Take());
    end;

    [TryFunction]
    local procedure TryExecute(Parameters: Text)
    begin
        Report.Execute(Report::"LT OR RpExt Base", Parameters);
    end;

    [Test]
    procedure Execute_ParametersText_ControlNames()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        ExecuteWith('<Field name="PerZoneCtl">1</Field><Field name="MaxLinesCtl">8</Field><Field name="ZoneTextCtl">abc</Field><Field name="FactorCtl">1.5</Field><Field name="ZoneCodeCtl">q</Field>');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('execute|text', '');
        Observer.Expect('execute|code', '');
        Observer.Expect('log', 'PreReport perZone=No maxLines=0 zoneText= factor=0 zoneCode= name= base=0;BeforePreDataItem perZone=No maxLines=0 zoneText= factor=0 zoneCode= name= base=0;base PreDataItem;base Row 1;base Row 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_ParametersText_VariableAndFieldNames()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        ExecuteWith('<Field name="Params.Per Zone">1</Field><Field name="Params.Max Lines">8</Field><Field name="Params.Zone Text">abc</Field><Field name="Params.Factor">1.5</Field><Field name="Params.Zone Code">q</Field>');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('execute|text', '');
        Observer.Expect('execute|code', '');
        Observer.Expect('log', 'PreReport perZone=No maxLines=0 zoneText= factor=1.5 zoneCode= name= base=0;BeforePreDataItem perZone=No maxLines=0 zoneText= factor=1.5 zoneCode= name= base=0;base PreDataItem;base Row 1;base Row 2;');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_ParametersText_BaseTableFieldOnly()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        ExecuteWith('<Field name="Params.Name">viaName</Field><Field name="BaseNameCtl">viaCtl</Field>');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('execute|text', '');
        Observer.Expect('execute|code', '');
        Observer.Expect('log', 'PreReport perZone=No maxLines=0 zoneText= factor=0 zoneCode= name=viaName base=0;BeforePreDataItem perZone=No maxLines=0 zoneText= factor=0 zoneCode= name=viaName base=0;base PreDataItem;base Row 1;base Row 2;');
        Observer.Verify();
    end;

    // 7. The parameters text names a control on the extension's record by the quoted form BC itself writes ("Params.&quot;Per Zone&quot;").
    [Test]
    [HandlerFunctions('OkOnlyHandler')]
    procedure RunRequestPage_SeededByQuotedFieldName()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        Seed();
        ObserveParameters(Report.RunRequestPage(Report::"LT OR RpExt Base", ParametersText('<Field name="Params.&quot;Per Zone&quot;">true</Field><Field name="Params.&quot;Max Lines&quot;">8</Field><Field name="Params.&quot;Zone Text&quot;">abc</Field><Field name="Params.&quot;Zone Code&quot;">q</Field>')));
        Observer.Expect('options', '<Field name="BaseVal">0</Field><Field name="Params.&quot;Per Zone&quot;">true</Field><Field name="Params.&quot;Max Lines&quot;">8</Field><Field name="Params.&quot;Zone Text&quot;">abc</Field><Field name="Params.Factor">0</Field><Field name="Params.&quot;Zone Code&quot;">Q</Field><Field name="Params.Name" />');
        Observer.Expect('dataitems', '<DataItem name="BaseRow">VERSION(1) SORTING(Field1)</DataItem>');
        Observer.Expect('log', 'open: perZone=[Yes] maxLines=[8] zoneText=[abc] factor=[0.00] zoneCode=[Q] name=[] base=[0];');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_ParametersText_QuotedFieldNames()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        ExecuteWith('<Field name="Params.&quot;Per Zone&quot;">true</Field><Field name="Params.&quot;Max Lines&quot;">8</Field><Field name="Params.&quot;Zone Text&quot;">abc</Field><Field name="Params.&quot;Zone Code&quot;">q</Field>');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('execute|text', '');
        Observer.Expect('execute|code', '');
        Observer.Expect('log', 'PreReport perZone=Yes maxLines=8 zoneText=abc factor=0 zoneCode=Q name= base=0;BeforePreDataItem perZone=Yes maxLines=8 zoneText=abc factor=0 zoneCode=Q name= base=0;base PreDataItem;base Row 1;base Row 2;');
        Observer.Verify();
    end;

    // ---- Triggers on the request page of a reportextension that changes the run (al-runner issue 6924) ----
    // Objects: report 97206 "LT ORT RpExt Base", reportextension 97207 "LT ORT RpExt Ext", codeunit 97208 "LT ORT RpExt Handoff" (below).
    // The extension changes the run (a modify() OnBeforePreDataItem, OnPreReport, procedures of its own) and declares OnOpenPage,
    // OnClosePage and OnQueryClosePage on its request page, an OnValidate on a control bound to a field of its own record variable,
    // and an OnAfterValidate on a control of the base. The base request page has OnOpenPage and OnClosePage. The log says which
    // trigger ran, in order, and what the extension's globals held there: a flag set in OnOpenPage, a record read with Get in
    // OnOpenPage, the record variable the controls show, and a value a procedure of the extension set before the run.
    // Matrix: close (OK, Cancel), entry (Report.Run, RunModal on a variable after a procedure call, RunRequestPage, Execute,
    // Run without the page), the OnValidate raising an error, a Notification sent from OnOpenPage with no handler.

    local procedure SeedOrt()
    var
        Loc: Record "LT OR Pick Params";
        Handoff: Codeunit "LT ORT RpExt Handoff";
    begin
        Seed();
        Loc.DeleteAll();
        Loc.Code := 'LOC';
        Loc.Name := 'loc';
        Loc."Per Zone" := true;
        Loc."Max Lines" := 40;
        Loc.Insert();
        Commit();
        Handoff.Reset();
    end;

    local procedure OrtControls(var RP: TestRequestPage "LT ORT RpExt Base"; Step: Text)
    begin
        ExtLog.Add(Step + ': perZone=[' + RP.OrtPerZoneCtl.Value() + '] maxLines=[' + RP.OrtMaxLinesCtl.Value() + '] base=[' + RP.OrtBaseCtl.Value() + ']');
    end;

    local procedure TakeOrt()
    var
        Handoff: Codeunit "LT ORT RpExt Handoff";
    begin
        Observer.Observe('log', ExtLog.Take());
        Observer.Observe('handoff', Handoff.Take());
    end;

    // 8. Report.Run, OK after setting a control of the extension (OnValidate) and of the base (OnAfterValidate).
    [Test]
    [HandlerFunctions('OrtSetHandler')]
    procedure Run_ExtRequestPageTriggers_OK_OrderAndGlobals()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        SeedOrt();
        Report.Run(Report::"LT ORT RpExt Base");
        TakeOrt();
        Observer.Expect('log', 'base open base=0;ext open opened=No loc=[] perZone=No maxLines=0 base=1;open: perZone=[Yes] maxLines=[0] base=[1];ext validate maxLines=12 loc=[LOC] locPerZone=Yes;ext aftervalidate base=3;set: perZone=[Yes] maxLines=[12] base=[3];ext queryclose action=OK;base close base=3;ext close opened=Yes perZone=Yes maxLines=12;base PreReport base=3;ext PreReport opened=Yes loc=[LOC] perZone=Yes maxLines=12 explicit=No base=3;ext BeforePreDataItem opened=Yes loc=[LOC] perZone=Yes maxLines=12 explicit=No base=3;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Expect('handoff', 'close perZone=Yes maxLines=12;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OrtSetHandler(var RP: TestRequestPage "LT ORT RpExt Base")
    begin
        OrtControls(RP, 'open');
        RP.OrtMaxLinesCtl.SetValue(12);
        RP.OrtBaseCtl.SetValue(3);
        OrtControls(RP, 'set');
        RP.OK().Invoke();
    end;

    // 9. Report.Run, OK with nothing set: what OnOpenPage set reaches OnClosePage, OnPreReport and OnBeforePreDataItem.
    [Test]
    [HandlerFunctions('OrtOkHandler')]
    procedure Run_ExtRequestPageTriggers_OK_NothingSet()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        SeedOrt();
        Report.Run(Report::"LT ORT RpExt Base");
        TakeOrt();
        Observer.Expect('log', 'base open base=0;ext open opened=No loc=[] perZone=No maxLines=0 base=1;open: perZone=[Yes] maxLines=[0] base=[1];ext queryclose action=OK;base close base=1;ext close opened=Yes perZone=Yes maxLines=0;base PreReport base=1;ext PreReport opened=Yes loc=[LOC] perZone=Yes maxLines=0 explicit=No base=1;ext BeforePreDataItem opened=Yes loc=[LOC] perZone=Yes maxLines=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Expect('handoff', 'close perZone=Yes maxLines=0;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OrtOkHandler(var RP: TestRequestPage "LT ORT RpExt Base")
    begin
        OrtControls(RP, 'open');
        RP.OK().Invoke();
    end;

    // 10. Report.Run, Cancel: which request page triggers run, nothing of the run.
    [Test]
    [HandlerFunctions('OrtCancelHandler')]
    procedure Run_ExtRequestPageTriggers_Cancel()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        SeedOrt();
        Report.Run(Report::"LT ORT RpExt Base");
        TakeOrt();
        Observer.Expect('log', 'base open base=0;ext open opened=No loc=[] perZone=No maxLines=0 base=1;ext validate maxLines=5 loc=[LOC] locPerZone=Yes;ext queryclose action=Cancel;base close base=1;ext close opened=Yes perZone=Yes maxLines=5;');
        Observer.Expect('handoff', 'close perZone=Yes maxLines=5;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OrtCancelHandler(var RP: TestRequestPage "LT ORT RpExt Base")
    begin
        RP.OrtMaxLinesCtl.SetValue(5);
        RP.Cancel().Invoke();
    end;

    // 11. A procedure of the extension called on a report variable before RunModal (the partner shape: an event subscriber
    // hands the parameters to the extension, then the base opens the page): the value survives OnOpenPage and reaches the run.
    [Test]
    [HandlerFunctions('OrtOkHandler')]
    procedure RunModal_ExtProcedureBeforeRun_ReachesTriggers()
    var
        Rep: Report "LT ORT RpExt Base";
        Params: Record "LT OR Pick Params";
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        SeedOrt();
        Params."Max Lines" := 7;
        Params."Per Zone" := false;
        Rep.SetParamsOrt(Params);
        Rep.RunModal();
        TakeOrt();
        Observer.Expect('log', 'ext set explicit maxLines=7;base open base=0;ext open opened=No loc=[] perZone=No maxLines=7 base=1;open: perZone=[No] maxLines=[7] base=[1];ext queryclose action=OK;base close base=1;ext close opened=Yes perZone=No maxLines=7;base PreReport base=1;ext PreReport opened=Yes loc=[LOC] perZone=No maxLines=7 explicit=Yes base=1;ext BeforePreDataItem opened=Yes loc=[LOC] perZone=No maxLines=7 explicit=Yes base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Expect('handoff', 'close perZone=No maxLines=7;');
        Observer.Verify();
    end;

    // 12. Report.RunRequestPage: the request page triggers and the parameters text, no run.
    [Test]
    [HandlerFunctions('OrtSetHandler')]
    procedure RunRequestPage_ExtRequestPageTriggers()
    var
        Parameters: Text;
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        SeedOrt();
        Parameters := Report.RunRequestPage(Report::"LT ORT RpExt Base");
        Observer.Observe('options', Dataset.Between(Parameters, '<Options>', '</Options>'));
        TakeOrt();
        Observer.Expect('options', '<Field name="BaseVal">3</Field><Field name="Params.&quot;Per Zone&quot;">true</Field><Field name="Params.&quot;Max Lines&quot;">12</Field>');
        Observer.Expect('log', 'base open base=0;ext open opened=No loc=[] perZone=No maxLines=0 base=1;open: perZone=[Yes] maxLines=[0] base=[1];ext validate maxLines=12 loc=[LOC] locPerZone=Yes;ext aftervalidate base=3;set: perZone=[Yes] maxLines=[12] base=[3];ext queryclose action=OK;base close base=3;ext close opened=Yes perZone=Yes maxLines=12;');
        Observer.Expect('handoff', 'close perZone=Yes maxLines=12;');
        Observer.Verify();
    end;

    // 13. Report.Execute with a parameter string and no page shown: measured on BC 27.5, 28.5 and 29.0, the request page triggers
    //     (base and extension OnOpenPage and OnClosePage) still run before OnPreReport, unlike Report.Run with UseRequestPage false (14).
    [Test]
    procedure Execute_NoPage_RequestPageTriggersStillRun()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        SeedOrt();
        Report.Execute(Report::"LT ORT RpExt Base", '<?xml version="1.0" standalone="yes"?><ReportParameters name="LT ORT RpExt Base" id="' + Format(Report::"LT ORT RpExt Base") + '"><Options></Options><DataItems></DataItems></ReportParameters>');
        TakeOrt();
        Observer.Expect('log', 'base open base=0;ext open opened=No loc=[] perZone=No maxLines=0 base=1;base close base=1;ext close opened=Yes perZone=Yes maxLines=0;base PreReport base=1;ext PreReport opened=Yes loc=[LOC] perZone=Yes maxLines=0 explicit=No base=1;ext BeforePreDataItem opened=Yes loc=[LOC] perZone=Yes maxLines=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Expect('handoff', 'close perZone=Yes maxLines=0;');
        Observer.Verify();
    end;

    // 14. Report.Run with UseRequestPage false: no request page trigger runs (unlike 13); the run triggers see the extension init.
    [Test]
    procedure Run_WithoutRequestPage_ExtRunTriggersOnly()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        SeedOrt();
        Report.Run(Report::"LT ORT RpExt Base", false);
        TakeOrt();
        Observer.Expect('log', 'base PreReport base=0;ext init perZone=Yes;ext PreReport opened=No loc=[LOC] perZone=Yes maxLines=0 explicit=No base=0;ext BeforePreDataItem opened=No loc=[LOC] perZone=Yes maxLines=0 explicit=No base=0;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Expect('handoff', 'predataitem perZone=Yes maxLines=0;');
        Observer.Verify();
    end;

    // 15. The extension's OnValidate raises an error (TestField on the record OnOpenPage read) when the handler sets the control.
    //     Measured on BC 27.5, 28.5 and 29.0: the error reaches the test wrapped as a control validation error (code TestValidation),
    //     and the control keeps its old value (maxLines=0) in OnClosePage.
    [Test]
    [HandlerFunctions('OrtErrorHandler')]
    procedure Run_ExtControlOnValidateError_ReachesTheTest()
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        SeedOrt();
        ClearLastError();
        asserterror Report.Run(Report::"LT ORT RpExt Base");
        Observer.ObserveError('run');
        TakeOrt();
        Observer.Expect('run|text', 'Validation error for Field: OrtMaxLinesCtl,  Message = ''Per Zone must be equal to ''No''  in LT OR Pick Params: Code=LOC. Current value is ''Yes''.''');
        Observer.Expect('run|code', 'TestValidation');
        Observer.Expect('log', 'base open base=0;ext open opened=No loc=[] perZone=No maxLines=0 base=1;ext validate maxLines=99 loc=[LOC] locPerZone=Yes;ext queryclose action=Cancel;base close base=1;ext close opened=Yes perZone=Yes maxLines=0;');
        Observer.Expect('handoff', 'close perZone=Yes maxLines=0;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OrtErrorHandler(var RP: TestRequestPage "LT ORT RpExt Base")
    begin
        RP.OrtMaxLinesCtl.SetValue(99);
        ExtLog.Add('after SetValue 99');
        RP.OK().Invoke();
    end;

    // 16. The extension's OnOpenPage sends a Notification and the test declares no SendNotificationHandler.
    [Test]
    [HandlerFunctions('OrtOkHandler')]
    procedure Run_ExtOnOpenPageSendsNotification_NoHandler()
    var
        Handoff: Codeunit "LT ORT RpExt Handoff";
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        SeedOrt();
        Handoff.SetSendNotification(true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunOrt()));
        Observer.ObserveError('run');
        TakeOrt();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('log', 'base open base=0;ext notification sent;ext open opened=No loc=[] perZone=No maxLines=0 base=1;open: perZone=[Yes] maxLines=[0] base=[1];ext queryclose action=OK;base close base=1;ext close opened=Yes perZone=Yes maxLines=0;base PreReport base=1;ext PreReport opened=Yes loc=[LOC] perZone=Yes maxLines=0 explicit=No base=1;ext BeforePreDataItem opened=Yes loc=[LOC] perZone=Yes maxLines=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Expect('handoff', 'close perZone=Yes maxLines=0;');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRunOrt()
    begin
        Report.Run(Report::"LT ORT RpExt Base");
    end;

    // ---- Optional cells of the review of the request page probe: a procedure of the extension on a report variable before
    // RunRequestPage and Run, and the base report in another app (al-runner issue 6924) ----
    // Not measured: the cross-app variants (base report in XApp A, extension in the main app) of cells 8 to 10 and 12 to 16 (Run with
    // OK after setting controls, Run with nothing set, Run with Cancel, RunRequestPage, Execute without a page, Run without the request
    // page, the OnValidate error, the OnOpenPage notification); only the cell 11 shape (cell 19) is taken across apps.

    // 17. A procedure of the extension called on a report variable before RunRequestPage (cell 12 uses the static Report.RunRequestPage):
    // the request page triggers and the parameters text, no run.
    [Test]
    [HandlerFunctions('OrtOkHandler')]
    procedure RunRequestPage_ReportVariable_ExtProcedureBefore_ReachesTriggers()
    var
        Rep: Report "LT ORT RpExt Base";
        Params: Record "LT OR Pick Params";
        Parameters: Text;
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        SeedOrt();
        Params."Max Lines" := 7;
        Params."Per Zone" := false;
        Rep.SetParamsOrt(Params);
        Parameters := Rep.RunRequestPage();
        Observer.Observe('options', Dataset.Between(Parameters, '<Options>', '</Options>'));
        TakeOrt();
        Observer.Expect('options', '<Field name="BaseVal">1</Field><Field name="Params.&quot;Per Zone&quot;">false</Field><Field name="Params.&quot;Max Lines&quot;">7</Field>');
        Observer.Expect('log', 'ext set explicit maxLines=7;base open base=0;ext open opened=No loc=[] perZone=No maxLines=7 base=1;open: perZone=[No] maxLines=[7] base=[1];ext queryclose action=OK;base close base=1;ext close opened=Yes perZone=No maxLines=7;');
        Observer.Expect('handoff', 'close perZone=No maxLines=7;');
        Observer.Verify();
    end;

    // 18. A procedure of the extension called on a report variable before Run (not RunModal, cell 11).
    [Test]
    [HandlerFunctions('OrtOkHandler')]
    procedure Run_ReportVariable_ExtProcedureBefore_ReachesTriggers()
    var
        Rep: Report "LT ORT RpExt Base";
        Params: Record "LT OR Pick Params";
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        SeedOrt();
        Params."Max Lines" := 7;
        Params."Per Zone" := false;
        Rep.SetParamsOrt(Params);
        Rep.Run();
        TakeOrt();
        Observer.Expect('log', 'ext set explicit maxLines=7;base open base=0;ext open opened=No loc=[] perZone=No maxLines=7 base=1;open: perZone=[No] maxLines=[7] base=[1];ext queryclose action=OK;base close base=1;ext close opened=Yes perZone=No maxLines=7;base PreReport base=1;ext PreReport opened=Yes loc=[LOC] perZone=No maxLines=7 explicit=Yes base=1;ext BeforePreDataItem opened=Yes loc=[LOC] perZone=No maxLines=7 explicit=Yes base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Expect('handoff', 'close perZone=No maxLines=7;');
        Observer.Verify();
    end;

    // 19. Cell 11 with the base report in another app: report 54109 "XA ORT RpExt Base" in XApp A, its reportextension 97209
    // "LT ORX RpExt Ext" in this app (the partner shape: an extension of a Base Application report). Both write to log 54109.
    [Test]
    [HandlerFunctions('OrxOkHandler')]
    procedure RunModal_CrossAppBase_ExtProcedureBeforeRun_ReachesTriggers()
    var
        Rep: Report "XA ORT RpExt Base";
        Params: Record "LT OR Pick Params";
        XLog: Codeunit "XA ORT RpExt Log";
        Handoff: Codeunit "LT ORT RpExt Handoff";
    begin
        ExtLog.Reset();
        ExtLog.Reset();
        ExtLog.Reset();
        SeedOrt();
        XLog.Take();
        Params."Max Lines" := 7;
        Params."Per Zone" := false;
        Rep.SetParamsOrx(Params);
        Rep.RunModal();
        Observer.Observe('log', XLog.Take());
        Observer.Observe('handoff', Handoff.Take());
        Observer.Expect('log', 'ext set explicit maxLines=7;base open base=0;ext open opened=No loc=[] perZone=No maxLines=7 base=1;open: perZone=[No] maxLines=[7] base=[1];ext queryclose action=OK;base close base=1;ext close opened=Yes perZone=No maxLines=7;base PreReport base=1;ext PreReport opened=Yes loc=[LOC] perZone=No maxLines=7 explicit=Yes base=1;ext BeforePreDataItem opened=Yes loc=[LOC] perZone=No maxLines=7 explicit=Yes base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Expect('handoff', 'close perZone=No maxLines=7;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OrxOkHandler(var RP: TestRequestPage "XA ORT RpExt Base")
    var
        XLog: Codeunit "XA ORT RpExt Log";
    begin
        XLog.Add('open: perZone=[' + RP.OrxPerZoneCtl.Value() + '] maxLines=[' + RP.OrxMaxLinesCtl.Value() + '] base=[' + RP.OrxBaseCtl.Value() + ']');
        RP.OK().Invoke();
    end;

    // ---- The letter head shape (al-runner issue 6924, runner pull request 10995): a base report with RDLCLayout and WordLayout,
    // DefaultLayout, EnableExternalImages = true and a request page whose OnInit sets a control, extended with RDLCLayout from a
    // dependent app, run on a report variable after Commit with a RequestPageHandler that reads the control ----
    // Objects: reports 87870 to 87873 and log codeunit 87874 in XApp A (tests/al-language-xapp-a/RhlXaObjects.al), report 87880 and
    // reportextensions 87881 to 87884 in this app (RhlExtObjects.al). The log holds the handler mode, the triggers of base and
    // extension in order, and what the handler read. Cells RHL_<shape>_<route>_<outcome>, 20 in all:
    //   shape: XCols (base RDLC + Word, DefaultLayout = RDLC; extension of this app with RDLCLayout, an added column on Lines and
    //   modify(Lines) OnBeforePreDataItem and OnAfterAfterGetRecord: the partner shape), XLayoutOnly (extension with only RDLCLayout),
    //   XWordDefault (XCols with DefaultLayout = Word), XNoExt (no extension), SameApp (XCols with base and extension in this app).
    //   route: Read (the handler reads the control and returns without an action: the partner shape), OK, Cancel, NoPage
    //   (UseRequestPage(false), no handler). Each name ends in the measured outcome.
    // Observed: run (ok, or the error text and code), log, default (Report.DefaultLayout). The rendered output is not read.
    //   Result: measured on BC 27.5, 28.5 and 29.0, all 20 cells alike on the three versions. With UseRequestPage(false) the report
    //   runs; a reportextension of a dependent app with RDLCLayout, an added column and modify(Lines) triggers runs its
    //   OnBeforePreDataItem before the base OnPreDataItem and its OnAfterAfterGetRecord after each base OnAfterGetRecord, the same
    //   order as with base and extension in one app; an extension with only RDLCLayout adds no trigger. Report.DefaultLayout keeps
    //   the base value (RDLC, Word for XWordDefault): the RDLCLayout of the extension does not change it. With the request page the
    //   base OnInit and OnOpenPage run before the handler, which reads the control as Yes; a handler that returns without an action
    //   and one that invokes Cancel both end the run with no error and no dataset trigger. RP.OK().Invoke() in this handler (report
    //   variable, Rep.Run() inside a TryFunction after Commit) raises 'The built-in action = OK is not found on the page.' with
    //   code TestActionNotFound on every shape, with or without an extension; the cause of that difference from the static
    //   Report.Run cells above is not isolated here.

    // 20. RHL_XCols_Read_NoDataset: base in XApp A, extension in this app with RDLCLayout, an added column and modify(Lines) triggers (the partner shape); the handler reads the request page control and returns without an action (the partner shape).
    // CLAIM: Report.Run on a report variable, base in XApp A, extension in this app with RDLCLayout, an added column and modify(Lines) triggers (the partner shape); the handler reads the request page control and returns without an action (the partner shape): measured alike on BC 27.5, 28.5 and 29.0: no error, the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout RDLC.
    [Test]
    [HandlerFunctions('RhlHandlerXCols')]
    procedure RHL_XCols_Read_NoDataset()
    var
        Rep: Report "XA RHL Base Rdlc Ext";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(1);
        Commit();
        ClearLastError();
        if RhlTryXCols(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base Rdlc Ext")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 21. RHL_XCols_OK_OkNotFound: base in XApp A, extension in this app with RDLCLayout, an added column and modify(Lines) triggers (the partner shape); the handler reads the control and invokes OK.
    // CLAIM: Report.Run on a report variable, base in XApp A, extension in this app with RDLCLayout, an added column and modify(Lines) triggers (the partner shape); the handler reads the control and invokes OK: measured alike on BC 27.5, 28.5 and 29.0: error 'The built-in action = OK is not found on the page.' (code TestActionNotFound), the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout RDLC.
    [Test]
    [HandlerFunctions('RhlHandlerXCols')]
    procedure RHL_XCols_OK_OkNotFound()
    var
        Rep: Report "XA RHL Base Rdlc Ext";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(2);
        Commit();
        ClearLastError();
        if RhlTryXCols(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base Rdlc Ext")));
        Observer.Expect('run', 'error:The built-in action = OK is not found on the page.|TestActionNotFound');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 22. RHL_XCols_Cancel_NoDataset: base in XApp A, extension in this app with RDLCLayout, an added column and modify(Lines) triggers (the partner shape); the handler reads the control and invokes Cancel.
    // CLAIM: Report.Run on a report variable, base in XApp A, extension in this app with RDLCLayout, an added column and modify(Lines) triggers (the partner shape); the handler reads the control and invokes Cancel: measured alike on BC 27.5, 28.5 and 29.0: no error, the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout RDLC.
    [Test]
    [HandlerFunctions('RhlHandlerXCols')]
    procedure RHL_XCols_Cancel_NoDataset()
    var
        Rep: Report "XA RHL Base Rdlc Ext";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(3);
        Commit();
        ClearLastError();
        if RhlTryXCols(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base Rdlc Ext")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 23. RHL_XCols_NoPage_ExtTriggersRun: base in XApp A, extension in this app with RDLCLayout, an added column and modify(Lines) triggers (the partner shape); UseRequestPage(false) before Run, no handler.
    // CLAIM: Report.Run on a report variable, base in XApp A, extension in this app with RDLCLayout, an added column and modify(Lines) triggers (the partner shape); UseRequestPage(false) before Run, no handler: measured alike on BC 27.5, 28.5 and 29.0: no error, the dataset runs; triggers in order base InitReport;base rp Init;base PreReport letter=Yes;ext Lines BeforePre;base Lines Pre;base Line 1;ext Line 1;base Line 2;ext Line 2;base PostReport; Report.DefaultLayout RDLC.
    [Test]
    procedure RHL_XCols_NoPage_ExtTriggersRun()
    var
        Rep: Report "XA RHL Base Rdlc Ext";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(0);
        Commit();
        Rep.UseRequestPage(false);
        ClearLastError();
        if RhlTryXCols(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base Rdlc Ext")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base PreReport letter=Yes;ext Lines BeforePre;base Lines Pre;base Line 1;ext Line 1;base Line 2;ext Line 2;base PostReport;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 24. RHL_XLayoutOnly_Read_NoDataset: base in XApp A, extension in this app with only RDLCLayout; the handler reads the request page control and returns without an action (the partner shape).
    // CLAIM: Report.Run on a report variable, base in XApp A, extension in this app with only RDLCLayout; the handler reads the request page control and returns without an action (the partner shape): measured alike on BC 27.5, 28.5 and 29.0: no error, the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout RDLC.
    [Test]
    [HandlerFunctions('RhlHandlerXLayoutOnly')]
    procedure RHL_XLayoutOnly_Read_NoDataset()
    var
        Rep: Report "XA RHL Base Rdlc LayoutOnly";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(1);
        Commit();
        ClearLastError();
        if RhlTryXLayoutOnly(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base Rdlc LayoutOnly")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 25. RHL_XLayoutOnly_OK_OkNotFound: base in XApp A, extension in this app with only RDLCLayout; the handler reads the control and invokes OK.
    // CLAIM: Report.Run on a report variable, base in XApp A, extension in this app with only RDLCLayout; the handler reads the control and invokes OK: measured alike on BC 27.5, 28.5 and 29.0: error 'The built-in action = OK is not found on the page.' (code TestActionNotFound), the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout RDLC.
    [Test]
    [HandlerFunctions('RhlHandlerXLayoutOnly')]
    procedure RHL_XLayoutOnly_OK_OkNotFound()
    var
        Rep: Report "XA RHL Base Rdlc LayoutOnly";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(2);
        Commit();
        ClearLastError();
        if RhlTryXLayoutOnly(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base Rdlc LayoutOnly")));
        Observer.Expect('run', 'error:The built-in action = OK is not found on the page.|TestActionNotFound');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 26. RHL_XLayoutOnly_Cancel_NoDataset: base in XApp A, extension in this app with only RDLCLayout; the handler reads the control and invokes Cancel.
    // CLAIM: Report.Run on a report variable, base in XApp A, extension in this app with only RDLCLayout; the handler reads the control and invokes Cancel: measured alike on BC 27.5, 28.5 and 29.0: no error, the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout RDLC.
    [Test]
    [HandlerFunctions('RhlHandlerXLayoutOnly')]
    procedure RHL_XLayoutOnly_Cancel_NoDataset()
    var
        Rep: Report "XA RHL Base Rdlc LayoutOnly";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(3);
        Commit();
        ClearLastError();
        if RhlTryXLayoutOnly(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base Rdlc LayoutOnly")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 27. RHL_XLayoutOnly_NoPage_BaseTriggersOnly: base in XApp A, extension in this app with only RDLCLayout; UseRequestPage(false) before Run, no handler.
    // CLAIM: Report.Run on a report variable, base in XApp A, extension in this app with only RDLCLayout; UseRequestPage(false) before Run, no handler: measured alike on BC 27.5, 28.5 and 29.0: no error, the dataset runs; triggers in order base InitReport;base rp Init;base PreReport letter=Yes;base Lines Pre;base Line 1;base Line 2;base PostReport; Report.DefaultLayout RDLC.
    [Test]
    procedure RHL_XLayoutOnly_NoPage_BaseTriggersOnly()
    var
        Rep: Report "XA RHL Base Rdlc LayoutOnly";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(0);
        Commit();
        Rep.UseRequestPage(false);
        ClearLastError();
        if RhlTryXLayoutOnly(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base Rdlc LayoutOnly")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base PreReport letter=Yes;base Lines Pre;base Line 1;base Line 2;base PostReport;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 28. RHL_XWordDefault_Read_NoDataset: as XCols with DefaultLayout = Word on the base; the handler reads the request page control and returns without an action (the partner shape).
    // CLAIM: Report.Run on a report variable, as XCols with DefaultLayout = Word on the base; the handler reads the request page control and returns without an action (the partner shape): measured alike on BC 27.5, 28.5 and 29.0: no error, the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout Word.
    [Test]
    [HandlerFunctions('RhlHandlerXWordDefault')]
    procedure RHL_XWordDefault_Read_NoDataset()
    var
        Rep: Report "XA RHL Base Word Ext";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(1);
        Commit();
        ClearLastError();
        if RhlTryXWordDefault(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base Word Ext")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'Word');
        Observer.Verify();
    end;

    // 29. RHL_XWordDefault_OK_OkNotFound: as XCols with DefaultLayout = Word on the base; the handler reads the control and invokes OK.
    // CLAIM: Report.Run on a report variable, as XCols with DefaultLayout = Word on the base; the handler reads the control and invokes OK: measured alike on BC 27.5, 28.5 and 29.0: error 'The built-in action = OK is not found on the page.' (code TestActionNotFound), the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout Word.
    [Test]
    [HandlerFunctions('RhlHandlerXWordDefault')]
    procedure RHL_XWordDefault_OK_OkNotFound()
    var
        Rep: Report "XA RHL Base Word Ext";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(2);
        Commit();
        ClearLastError();
        if RhlTryXWordDefault(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base Word Ext")));
        Observer.Expect('run', 'error:The built-in action = OK is not found on the page.|TestActionNotFound');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'Word');
        Observer.Verify();
    end;

    // 30. RHL_XWordDefault_Cancel_NoDataset: as XCols with DefaultLayout = Word on the base; the handler reads the control and invokes Cancel.
    // CLAIM: Report.Run on a report variable, as XCols with DefaultLayout = Word on the base; the handler reads the control and invokes Cancel: measured alike on BC 27.5, 28.5 and 29.0: no error, the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout Word.
    [Test]
    [HandlerFunctions('RhlHandlerXWordDefault')]
    procedure RHL_XWordDefault_Cancel_NoDataset()
    var
        Rep: Report "XA RHL Base Word Ext";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(3);
        Commit();
        ClearLastError();
        if RhlTryXWordDefault(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base Word Ext")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'Word');
        Observer.Verify();
    end;

    // 31. RHL_XWordDefault_NoPage_ExtTriggersRun: as XCols with DefaultLayout = Word on the base; UseRequestPage(false) before Run, no handler.
    // CLAIM: Report.Run on a report variable, as XCols with DefaultLayout = Word on the base; UseRequestPage(false) before Run, no handler: measured alike on BC 27.5, 28.5 and 29.0: no error, the dataset runs; triggers in order base InitReport;base rp Init;base PreReport letter=Yes;ext Lines BeforePre;base Lines Pre;base Line 1;ext Line 1;base Line 2;ext Line 2;base PostReport; Report.DefaultLayout Word.
    [Test]
    procedure RHL_XWordDefault_NoPage_ExtTriggersRun()
    var
        Rep: Report "XA RHL Base Word Ext";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(0);
        Commit();
        Rep.UseRequestPage(false);
        ClearLastError();
        if RhlTryXWordDefault(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base Word Ext")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base PreReport letter=Yes;ext Lines BeforePre;base Lines Pre;base Line 1;ext Line 1;base Line 2;ext Line 2;base PostReport;');
        Observer.Expect('default', 'Word');
        Observer.Verify();
    end;

    // 32. RHL_XNoExt_Read_NoDataset: base in XApp A without an extension (control); the handler reads the request page control and returns without an action (the partner shape).
    // CLAIM: Report.Run on a report variable, base in XApp A without an extension (control); the handler reads the request page control and returns without an action (the partner shape): measured alike on BC 27.5, 28.5 and 29.0: no error, the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout RDLC.
    [Test]
    [HandlerFunctions('RhlHandlerXNoExt')]
    procedure RHL_XNoExt_Read_NoDataset()
    var
        Rep: Report "XA RHL Base No Ext";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(1);
        Commit();
        ClearLastError();
        if RhlTryXNoExt(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base No Ext")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 33. RHL_XNoExt_OK_OkNotFound: base in XApp A without an extension (control); the handler reads the control and invokes OK.
    // CLAIM: Report.Run on a report variable, base in XApp A without an extension (control); the handler reads the control and invokes OK: measured alike on BC 27.5, 28.5 and 29.0: error 'The built-in action = OK is not found on the page.' (code TestActionNotFound), the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout RDLC.
    [Test]
    [HandlerFunctions('RhlHandlerXNoExt')]
    procedure RHL_XNoExt_OK_OkNotFound()
    var
        Rep: Report "XA RHL Base No Ext";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(2);
        Commit();
        ClearLastError();
        if RhlTryXNoExt(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base No Ext")));
        Observer.Expect('run', 'error:The built-in action = OK is not found on the page.|TestActionNotFound');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 34. RHL_XNoExt_Cancel_NoDataset: base in XApp A without an extension (control); the handler reads the control and invokes Cancel.
    // CLAIM: Report.Run on a report variable, base in XApp A without an extension (control); the handler reads the control and invokes Cancel: measured alike on BC 27.5, 28.5 and 29.0: no error, the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout RDLC.
    [Test]
    [HandlerFunctions('RhlHandlerXNoExt')]
    procedure RHL_XNoExt_Cancel_NoDataset()
    var
        Rep: Report "XA RHL Base No Ext";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(3);
        Commit();
        ClearLastError();
        if RhlTryXNoExt(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base No Ext")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 35. RHL_XNoExt_NoPage_BaseTriggersOnly: base in XApp A without an extension (control); UseRequestPage(false) before Run, no handler.
    // CLAIM: Report.Run on a report variable, base in XApp A without an extension (control); UseRequestPage(false) before Run, no handler: measured alike on BC 27.5, 28.5 and 29.0: no error, the dataset runs; triggers in order base InitReport;base rp Init;base PreReport letter=Yes;base Lines Pre;base Line 1;base Line 2;base PostReport; Report.DefaultLayout RDLC.
    [Test]
    procedure RHL_XNoExt_NoPage_BaseTriggersOnly()
    var
        Rep: Report "XA RHL Base No Ext";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(0);
        Commit();
        Rep.UseRequestPage(false);
        ClearLastError();
        if RhlTryXNoExt(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"XA RHL Base No Ext")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base PreReport letter=Yes;base Lines Pre;base Line 1;base Line 2;base PostReport;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 36. RHL_SameApp_Read_NoDataset: as XCols with base and extension both in this app (control for the app boundary); the handler reads the request page control and returns without an action (the partner shape).
    // CLAIM: Report.Run on a report variable, as XCols with base and extension both in this app (control for the app boundary); the handler reads the request page control and returns without an action (the partner shape): measured alike on BC 27.5, 28.5 and 29.0: no error, the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout RDLC.
    [Test]
    [HandlerFunctions('RhlHandlerSameApp')]
    procedure RHL_SameApp_Read_NoDataset()
    var
        Rep: Report "LT RHL Base Rdlc Same App";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(1);
        Commit();
        ClearLastError();
        if RhlTrySameApp(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"LT RHL Base Rdlc Same App")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 37. RHL_SameApp_OK_OkNotFound: as XCols with base and extension both in this app (control for the app boundary); the handler reads the control and invokes OK.
    // CLAIM: Report.Run on a report variable, as XCols with base and extension both in this app (control for the app boundary); the handler reads the control and invokes OK: measured alike on BC 27.5, 28.5 and 29.0: error 'The built-in action = OK is not found on the page.' (code TestActionNotFound), the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout RDLC.
    [Test]
    [HandlerFunctions('RhlHandlerSameApp')]
    procedure RHL_SameApp_OK_OkNotFound()
    var
        Rep: Report "LT RHL Base Rdlc Same App";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(2);
        Commit();
        ClearLastError();
        if RhlTrySameApp(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"LT RHL Base Rdlc Same App")));
        Observer.Expect('run', 'error:The built-in action = OK is not found on the page.|TestActionNotFound');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 38. RHL_SameApp_Cancel_NoDataset: as XCols with base and extension both in this app (control for the app boundary); the handler reads the control and invokes Cancel.
    // CLAIM: Report.Run on a report variable, as XCols with base and extension both in this app (control for the app boundary); the handler reads the control and invokes Cancel: measured alike on BC 27.5, 28.5 and 29.0: no error, the handler reads the control as Yes and no dataset trigger runs; triggers in order base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes; Report.DefaultLayout RDLC.
    [Test]
    [HandlerFunctions('RhlHandlerSameApp')]
    procedure RHL_SameApp_Cancel_NoDataset()
    var
        Rep: Report "LT RHL Base Rdlc Same App";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(3);
        Commit();
        ClearLastError();
        if RhlTrySameApp(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"LT RHL Base Rdlc Same App")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base rp Open letter=Yes;handler letter=Yes;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    // 39. RHL_SameApp_NoPage_ExtTriggersRun: as XCols with base and extension both in this app (control for the app boundary); UseRequestPage(false) before Run, no handler.
    // CLAIM: Report.Run on a report variable, as XCols with base and extension both in this app (control for the app boundary); UseRequestPage(false) before Run, no handler: measured alike on BC 27.5, 28.5 and 29.0: no error, the dataset runs; triggers in order base InitReport;base rp Init;base PreReport letter=Yes;ext Lines BeforePre;base Lines Pre;base Line 1;ext Line 1;base Line 2;ext Line 2;base PostReport; Report.DefaultLayout RDLC.
    [Test]
    procedure RHL_SameApp_NoPage_ExtTriggersRun()
    var
        Rep: Report "LT RHL Base Rdlc Same App";
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Take();
        RhlLog.SetMode(0);
        Commit();
        Rep.UseRequestPage(false);
        ClearLastError();
        if RhlTrySameApp(Rep) then
            Observer.Observe('run', 'ok')
        else
            Observer.Observe('run', 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        Observer.Observe('log', RhlLog.Take());
        Observer.Observe('default', Format(Report.DefaultLayout(Report::"LT RHL Base Rdlc Same App")));
        Observer.Expect('run', 'ok');
        Observer.Expect('log', 'base InitReport;base rp Init;base PreReport letter=Yes;ext Lines BeforePre;base Lines Pre;base Line 1;ext Line 1;base Line 2;ext Line 2;base PostReport;');
        Observer.Expect('default', 'RDLC');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure RhlTryXCols(var Rep: Report "XA RHL Base Rdlc Ext")
    begin
        Rep.Run();
    end;

    [RequestPageHandler]
    procedure RhlHandlerXCols(var RP: TestRequestPage "XA RHL Base Rdlc Ext")
    var
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Add('handler letter=' + RP.RhlLetterCtl.Value());
        case RhlLog.Mode() of
            2:
                RP.OK().Invoke();
            3:
                RP.Cancel().Invoke();
        end;
    end;

    [TryFunction]
    local procedure RhlTryXLayoutOnly(var Rep: Report "XA RHL Base Rdlc LayoutOnly")
    begin
        Rep.Run();
    end;

    [RequestPageHandler]
    procedure RhlHandlerXLayoutOnly(var RP: TestRequestPage "XA RHL Base Rdlc LayoutOnly")
    var
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Add('handler letter=' + RP.RhlLetterCtl.Value());
        case RhlLog.Mode() of
            2:
                RP.OK().Invoke();
            3:
                RP.Cancel().Invoke();
        end;
    end;

    [TryFunction]
    local procedure RhlTryXWordDefault(var Rep: Report "XA RHL Base Word Ext")
    begin
        Rep.Run();
    end;

    [RequestPageHandler]
    procedure RhlHandlerXWordDefault(var RP: TestRequestPage "XA RHL Base Word Ext")
    var
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Add('handler letter=' + RP.RhlLetterCtl.Value());
        case RhlLog.Mode() of
            2:
                RP.OK().Invoke();
            3:
                RP.Cancel().Invoke();
        end;
    end;

    [TryFunction]
    local procedure RhlTryXNoExt(var Rep: Report "XA RHL Base No Ext")
    begin
        Rep.Run();
    end;

    [RequestPageHandler]
    procedure RhlHandlerXNoExt(var RP: TestRequestPage "XA RHL Base No Ext")
    var
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Add('handler letter=' + RP.RhlLetterCtl.Value());
        case RhlLog.Mode() of
            2:
                RP.OK().Invoke();
            3:
                RP.Cancel().Invoke();
        end;
    end;

    [TryFunction]
    local procedure RhlTrySameApp(var Rep: Report "LT RHL Base Rdlc Same App")
    begin
        Rep.Run();
    end;

    [RequestPageHandler]
    procedure RhlHandlerSameApp(var RP: TestRequestPage "LT RHL Base Rdlc Same App")
    var
        RhlLog: Codeunit "XA RHL Log";
    begin
        RhlLog.Add('handler letter=' + RP.RhlLetterCtl.Value());
        case RhlLog.Mode() of
            2:
                RP.OK().Invoke();
            3:
                RP.Cancel().Invoke();
        end;
    end;
}

// local object: the report and the reportextension are under test (triggers on the request page of a reportextension that
// changes the run); the handoff codeunit stands for the SingleInstance codeunit such an extension hands its parameters to.
codeunit 97208 "LT ORT RpExt Handoff"
{
    SingleInstance = true;

    var
        Entries: Text;
        SendNote: Boolean;

    procedure Add(Where: Text; Params: Record "LT OR Pick Params")
    begin
        Entries += Where + ' perZone=' + Format(Params."Per Zone") + ' maxLines=' + Format(Params."Max Lines") + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;

    procedure Reset()
    begin
        Entries := '';
        SendNote := false;
    end;

    procedure SetSendNotification(NewSendNote: Boolean)
    begin
        SendNote := NewSendNote;
    end;

    procedure SendNotification(): Boolean
    begin
        exit(SendNote);
    end;
}

// local object: see codeunit 97208.
report 97206 "LT ORT RpExt Base"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(OrtRow; "W3 Row")
        {
            trigger OnPreDataItem()
            begin
                ExtLog.Add('base PreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                ExtLog.Add('base Row ' + Format(OrtRow.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(OrtOpts)
                {
                    field(OrtBaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            ExtLog.Add('base open base=' + Format(BaseVal));
            BaseVal := 1;
        end;

        trigger OnClosePage()
        begin
            ExtLog.Add('base close base=' + Format(BaseVal));
        end;
    }

    trigger OnPreReport()
    begin
        ExtLog.Add('base PreReport base=' + Format(BaseVal));
    end;

    trigger OnPostReport()
    begin
        ExtLog.Add('base PostReport');
    end;

    protected var
        BaseVal: Integer;

    var
        ExtLog: Codeunit "SH Trace";
}

// local object: see codeunit 97208.
reportextension 97207 "LT ORT RpExt Ext" extends "LT ORT RpExt Base"
{
    dataset
    {
        modify(OrtRow)
        {
            trigger OnBeforePreDataItem()
            begin
                if not Opened then
                    Handoff.Add('predataitem', Params);
                ReadOrt('ext BeforePreDataItem');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(OrtExtOpts)
                {
                    field(OrtPerZoneCtl; Params."Per Zone")
                    {
                        ApplicationArea = All;
                        Caption = 'Per zone';
                    }
                    field(OrtMaxLinesCtl; Params."Max Lines")
                    {
                        ApplicationArea = All;
                        Caption = 'Max lines';

                        trigger OnValidate()
                        begin
                            ExtLog.Add('ext validate maxLines=' + Format(Params."Max Lines") + ' loc=[' + Loc.Code + '] locPerZone=' + Format(Loc."Per Zone"));
                            if Params."Max Lines" = 99 then
                                Loc.TestField("Per Zone", false);
                        end;
                    }
                }
            }
            modify(OrtBaseCtl)
            {
                trigger OnAfterValidate()
                begin
                    ExtLog.Add('ext aftervalidate base=' + Format(BaseVal));
                end;
            }
        }

        trigger OnOpenPage()
        var
            Note: Notification;
        begin
            if Handoff.SendNotification() then begin
                Note.Message('Review the parameters.');
                Note.Scope := NotificationScope::LocalScope;
                Note.Send();
                ExtLog.Add('ext notification sent');
            end;
            ExtLog.Add('ext open opened=' + Format(Opened) + ' loc=[' + Loc.Code + '] perZone=' + Format(Params."Per Zone") + ' maxLines=' + Format(Params."Max Lines") + ' base=' + Format(BaseVal));
            InitOrt();
            Opened := true;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            ExtLog.Add('ext queryclose action=' + Format(CloseAction));
            exit(true);
        end;

        trigger OnClosePage()
        begin
            ExtLog.Add('ext close opened=' + Format(Opened) + ' perZone=' + Format(Params."Per Zone") + ' maxLines=' + Format(Params."Max Lines"));
            Handoff.Add('close', Params);
        end;
    }

    protected var
        Params: Record "LT OR Pick Params";
        Loc: Record "LT OR Pick Params";
        Opened: Boolean;
        Explicit: Boolean;

    var
        ExtLog: Codeunit "SH Trace";
        Handoff: Codeunit "LT ORT RpExt Handoff";

    trigger OnPreReport()
    begin
        if not Opened then begin
            InitOrt();
            ExtLog.Add('ext init perZone=' + Format(Params."Per Zone"));
        end;
        ReadOrt('ext PreReport');
    end;

    procedure SetParamsOrt(NewParams: Record "LT OR Pick Params")
    begin
        Params."Max Lines" := NewParams."Max Lines";
        Params."Per Zone" := NewParams."Per Zone";
        Explicit := true;
        ExtLog.Add('ext set explicit maxLines=' + Format(Params."Max Lines"));
    end;

    local procedure InitOrt()
    begin
        Loc.Get('LOC');
        if Explicit then
            exit;
        Params."Per Zone" := Loc."Per Zone";
    end;

    local procedure ReadOrt(Where: Text)
    begin
        ExtLog.Add(Where + ' opened=' + Format(Opened) + ' loc=[' + Loc.Code + '] perZone=' + Format(Params."Per Zone") + ' maxLines=' + Format(Params."Max Lines") +
            ' explicit=' + Format(Explicit) + ' base=' + Format(BaseVal));
    end;
}

// local object: the reportextension is under test (cell 19: the same extension as 97207 on a base report in another app,
// report 54109 "XA ORT RpExt Base" in XApp A).
reportextension 97209 "LT ORX RpExt Ext" extends "XA ORT RpExt Base"
{
    dataset
    {
        modify(OrxRow)
        {
            trigger OnBeforePreDataItem()
            begin
                if not Opened then
                    Handoff.Add('predataitem', Params);
                ReadOrx('ext BeforePreDataItem');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(OrxExtOpts)
                {
                    field(OrxPerZoneCtl; Params."Per Zone")
                    {
                        ApplicationArea = All;
                        Caption = 'Per zone';
                    }
                    field(OrxMaxLinesCtl; Params."Max Lines")
                    {
                        ApplicationArea = All;
                        Caption = 'Max lines';

                        trigger OnValidate()
                        begin
                            XLog.Add('ext validate maxLines=' + Format(Params."Max Lines") + ' loc=[' + Loc.Code + '] locPerZone=' + Format(Loc."Per Zone"));
                        end;
                    }
                }
            }
            modify(OrxBaseCtl)
            {
                trigger OnAfterValidate()
                begin
                    XLog.Add('ext aftervalidate base=' + Format(BaseVal));
                end;
            }
        }

        trigger OnOpenPage()
        begin
            XLog.Add('ext open opened=' + Format(Opened) + ' loc=[' + Loc.Code + '] perZone=' + Format(Params."Per Zone") + ' maxLines=' + Format(Params."Max Lines") + ' base=' + Format(BaseVal));
            InitOrx();
            Opened := true;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            XLog.Add('ext queryclose action=' + Format(CloseAction));
            exit(true);
        end;

        trigger OnClosePage()
        begin
            XLog.Add('ext close opened=' + Format(Opened) + ' perZone=' + Format(Params."Per Zone") + ' maxLines=' + Format(Params."Max Lines"));
            Handoff.Add('close', Params);
        end;
    }

    protected var
        Params: Record "LT OR Pick Params";
        Loc: Record "LT OR Pick Params";
        Opened: Boolean;
        Explicit: Boolean;

    var
        XLog: Codeunit "XA ORT RpExt Log";
        Handoff: Codeunit "LT ORT RpExt Handoff";

    trigger OnPreReport()
    begin
        if not Opened then begin
            InitOrx();
            XLog.Add('ext init perZone=' + Format(Params."Per Zone"));
        end;
        ReadOrx('ext PreReport');
    end;

    procedure SetParamsOrx(NewParams: Record "LT OR Pick Params")
    begin
        Params."Max Lines" := NewParams."Max Lines";
        Params."Per Zone" := NewParams."Per Zone";
        Explicit := true;
        XLog.Add('ext set explicit maxLines=' + Format(Params."Max Lines"));
    end;

    local procedure InitOrx()
    begin
        Loc.Get('LOC');
        if Explicit then
            exit;
        Params."Per Zone" := Loc."Per Zone";
    end;

    local procedure ReadOrx(Where: Text)
    begin
        XLog.Add(Where + ' opened=' + Format(Opened) + ' loc=[' + Loc.Code + '] perZone=' + Format(Params."Per Zone") + ' maxLines=' + Format(Params."Max Lines") +
            ' explicit=' + Format(Explicit) + ' base=' + Format(BaseVal));
    end;
}
