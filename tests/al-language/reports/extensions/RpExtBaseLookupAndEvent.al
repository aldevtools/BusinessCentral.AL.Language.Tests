// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), W3 Row (table 67698), W3 Dataset (codeunit 67703); own objects 97224..97229, 97235 and 97236
//   (LT ORB Lookup Base, LT ORB Lookup Ext, LT ORB Event Base, LT ORB Event Ext, LT ORB RpExt Subs, LT ORB RpExt Base Trig,
//   LT ORB RpExt Log, LT ORB RpExt Static Subs).
// local object: the two base reports and their reportextensions are under test (what the BASE request page declares while a
//   reportextension changes the run and extends the request page with triggers of its own); the subscriber codeunit is the
//   subscriber of the integration event the base OnOpenPage raises; the log codeunit is SingleInstance so the reports, the
//   subscriber and the test write one log, and only this test codeunit reads it.
// Probe (al-runner issue 6924): W3RpExtRequestPage.al (codeunit 97205, cells 8 to 16) measures the triggers on the request page of
//   a reportextension that changes the run, over a base request page with plain controls, OnOpenPage and OnClosePage. This file adds
//   the two base shapes nothing measures yet, each under an extension of that same kind (a modify() OnBeforePreDataItem, OnPreReport,
//   a control of its own with OnValidate, an OnAfterValidate on a base control, OnOpenPage, OnQueryClosePage and OnClosePage):
//   A. the base request page has fields with an OnLookup trigger (one answers true with a new Text, one sets its variable and
//      answers false);
//   B. the base request page OnOpenPage raises an integration event of the report with var parameters, with no subscriber and with
//      a bound subscriber that writes them.
// Area (matrix):
//   A: the OnLookup declared and never invoked (OK); Lookup() on the field that answers true (OK, Cancel, RunRequestPage); Lookup()
//      on the field that answers false (OK); Report.Execute with no page.
//   B: no subscriber (OK); a bound subscriber that writes the var parameters (OK after setting controls, Cancel, RunRequestPage,
//      Report.Execute with no page, Report.Run with UseRequestPage false).
// The log says which trigger ran, in order, and what the base and extension globals held there.
// Status: measured on BC 27.5, 28.5 and 29.0 by CI, identical. Of note: an OnLookup that sets its variable and answers false
//   shows the new value on the control, and no OnValidate runs.
// C (follow-up of corpus PR 2019): a static subscriber (codeunit 97236, not bound manually, the shape of Microsoft's own
//   subscribers) of the same base OnOpenPage event: Run with OK, Report.Execute with no page, Report.Run with UseRequestPage false,
//   and the static and the bound subscriber together (which runs first). It acts only while the test turns it on
//   (LT ORB RpExt Log.SetStatic), so the A and B cells keep their values; Seed turns it off.
//   Measured on BC 27.5, 28.5 and 29.0 (identical): C1 to C3 follow the bound subscriber cells B2, B5 and B6 (with the static
//   subscriber's 9); in C4 the bound subscriber runs first (it reads base=1) and the static one second (it reads the bound
//   one's 7 and Handled = Yes, and its 9 is what the base reads).
// BC versions: 27.5+

// local object: see the file header.
codeunit 97235 "LT ORB RpExt Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        StaticOn: Boolean;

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

    procedure SetStatic(On: Boolean)
    begin
        StaticOn := On;
    end;

    procedure IsStatic(): Boolean
    begin
        exit(StaticOn);
    end;
}

// local object: see the file header.
report 97224 "LT ORB Lookup Base"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(LkRow; "W3 Row")
        {
            trigger OnPreDataItem()
            begin
                ExtLog.Add('base PreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                ExtLog.Add('base Row ' + Format(LkRow.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(LkOpts)
                {
                    field(LkBaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                    field(LkPickCtl; PickVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Pick';

                        trigger OnLookup(var Text: Text): Boolean
                        begin
                            ExtLog.Add('base lookup pick text=[' + Text + ']');
                            Text := 'P7';
                            exit(true);
                        end;

                        trigger OnValidate()
                        begin
                            ExtLog.Add('base validate pick=' + PickVal);
                        end;
                    }
                    field(LkSetCtl; SetVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Set';

                        trigger OnLookup(var Text: Text): Boolean
                        begin
                            ExtLog.Add('base lookup set text=[' + Text + ']');
                            SetVal := 5;
                            exit(false);
                        end;

                        trigger OnValidate()
                        begin
                            ExtLog.Add('base validate set=' + Format(SetVal));
                        end;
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
            ExtLog.Add('base close base=' + Format(BaseVal) + ' pick=[' + PickVal + '] set=' + Format(SetVal));
        end;
    }

    trigger OnPreReport()
    begin
        ExtLog.Add('base PreReport base=' + Format(BaseVal) + ' pick=[' + PickVal + '] set=' + Format(SetVal));
    end;

    trigger OnPostReport()
    begin
        ExtLog.Add('base PostReport');
    end;

    protected var
        BaseVal: Integer;
        PickVal: Code[10];
        SetVal: Integer;

    var
        ExtLog: Codeunit "LT ORB RpExt Log";
}

// local object: see the file header.
reportextension 97225 "LT ORB Lookup Ext" extends "LT ORB Lookup Base"
{
    dataset
    {
        modify(LkRow)
        {
            trigger OnBeforePreDataItem()
            begin
                ReadLk('ext BeforePreDataItem');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(LkExtOpts)
                {
                    field(LkExtMaxCtl; ExtMax)
                    {
                        ApplicationArea = All;
                        Caption = 'Max lines';

                        trigger OnValidate()
                        begin
                            ExtLog.Add('ext validate max=' + Format(ExtMax));
                        end;
                    }
                }
            }
            modify(LkPickCtl)
            {
                trigger OnAfterValidate()
                begin
                    ExtLog.Add('ext aftervalidate pick=' + PickVal);
                end;
            }
        }

        trigger OnOpenPage()
        begin
            ReadLk('ext open');
            ExtMax := 4;
            Opened := true;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            ExtLog.Add('ext queryclose action=' + Format(CloseAction));
            exit(true);
        end;

        trigger OnClosePage()
        begin
            ReadLk('ext close');
        end;
    }

    protected var
        ExtMax: Integer;
        Opened: Boolean;

    var
        ExtLog: Codeunit "LT ORB RpExt Log";

    trigger OnPreReport()
    begin
        ReadLk('ext PreReport');
    end;

    local procedure ReadLk(Where: Text)
    begin
        ExtLog.Add(Where + ' opened=' + Format(Opened) + ' max=' + Format(ExtMax) + ' base=' + Format(BaseVal) + ' pick=[' + PickVal + '] set=' + Format(SetVal));
    end;
}

// local object: see the file header.
report 97226 "LT ORB Event Base"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(EvRow; "W3 Row")
        {
            trigger OnPreDataItem()
            begin
                ExtLog.Add('base PreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                ExtLog.Add('base Row ' + Format(EvRow.Id));
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(EvOpts)
                {
                    field(EvBaseCtl; BaseVal)
                    {
                        ApplicationArea = All;
                        Caption = 'Base control';
                    }
                }
            }
        }

        trigger OnOpenPage()
        var
            Handled: Boolean;
        begin
            ExtLog.Add('base open base=' + Format(BaseVal));
            BaseVal := 1;
            OnOpenRequestPageORB(BaseVal, Handled);
            if Handled then
                BaseVal += 100;
            ExtLog.Add('base opened base=' + Format(BaseVal) + ' handled=' + Format(Handled));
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
        ExtLog: Codeunit "LT ORB RpExt Log";

    [IntegrationEvent(false, false)]
    local procedure OnOpenRequestPageORB(var NewBase: Integer; var Handled: Boolean)
    begin
    end;
}

// local object: see the file header.
reportextension 97227 "LT ORB Event Ext" extends "LT ORB Event Base"
{
    dataset
    {
        modify(EvRow)
        {
            trigger OnBeforePreDataItem()
            begin
                ReadEv('ext BeforePreDataItem');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(EvExtOpts)
                {
                    field(EvExtMaxCtl; ExtMax)
                    {
                        ApplicationArea = All;
                        Caption = 'Max lines';

                        trigger OnValidate()
                        begin
                            ExtLog.Add('ext validate max=' + Format(ExtMax));
                        end;
                    }
                }
            }
            modify(EvBaseCtl)
            {
                trigger OnAfterValidate()
                begin
                    ExtLog.Add('ext aftervalidate base=' + Format(BaseVal));
                end;
            }
        }

        trigger OnOpenPage()
        begin
            ReadEv('ext open');
            ExtMax := 4;
            Opened := true;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            ExtLog.Add('ext queryclose action=' + Format(CloseAction));
            exit(true);
        end;

        trigger OnClosePage()
        begin
            ReadEv('ext close');
        end;
    }

    protected var
        ExtMax: Integer;
        Opened: Boolean;

    var
        ExtLog: Codeunit "LT ORB RpExt Log";

    trigger OnPreReport()
    begin
        ReadEv('ext PreReport');
    end;

    local procedure ReadEv(Where: Text)
    begin
        ExtLog.Add(Where + ' opened=' + Format(Opened) + ' max=' + Format(ExtMax) + ' base=' + Format(BaseVal));
    end;
}

// local object: see the file header.
codeunit 97228 "LT ORB RpExt Subs"
{
    EventSubscriberInstance = Manual;

    var
        ExtLog: Codeunit "LT ORB RpExt Log";

    [EventSubscriber(ObjectType::Report, Report::"LT ORB Event Base", 'OnOpenRequestPageORB', '', false, false)]
    local procedure OnOpenRequestPageORB(var NewBase: Integer; var Handled: Boolean)
    begin
        ExtLog.Add('sub open base=' + Format(NewBase) + ' handled=' + Format(Handled));
        NewBase := 7;
        Handled := true;
    end;
}

// local object: see the file header. A static subscriber (no EventSubscriberInstance, so StaticAutomatic); it acts only while
// LT ORB RpExt Log.IsStatic() is true and writes other values than LT ORB RpExt Subs (9 instead of 7).
codeunit 97236 "LT ORB RpExt Static Subs"
{
    var
        ExtLog: Codeunit "LT ORB RpExt Log";

    [EventSubscriber(ObjectType::Report, Report::"LT ORB Event Base", 'OnOpenRequestPageORB', '', false, false)]
    local procedure OnOpenRequestPageORB(var NewBase: Integer; var Handled: Boolean)
    begin
        if not ExtLog.IsStatic() then
            exit;
        ExtLog.Add('static open base=' + Format(NewBase) + ' handled=' + Format(Handled));
        NewBase := 9;
        Handled := true;
    end;
}

codeunit 97229 "LT ORB RpExt Base Trig"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        ExtLog: Codeunit "LT ORB RpExt Log";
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
        ExtLog.SetStatic(false);
    end;

    local procedure LkControls(var RP: TestRequestPage "LT ORB Lookup Base"; Step: Text)
    begin
        ExtLog.Add(Step + ': max=[' + RP.LkExtMaxCtl.Value() + '] base=[' + RP.LkBaseCtl.Value() + '] pick=[' + RP.LkPickCtl.Value() + '] set=[' + RP.LkSetCtl.Value() + ']');
    end;

    local procedure EvControls(var RP: TestRequestPage "LT ORB Event Base"; Step: Text)
    begin
        ExtLog.Add(Step + ': max=[' + RP.EvExtMaxCtl.Value() + '] base=[' + RP.EvBaseCtl.Value() + ']');
    end;

    local procedure EmptyParameters(Name: Text; Id: Integer): Text
    begin
        exit('<?xml version="1.0" standalone="yes"?><ReportParameters name="' + Name + '" id="' + Format(Id) + '"><Options></Options><DataItems></DataItems></ReportParameters>');
    end;

    // ---- A. The base request page has fields with an OnLookup trigger ----

    // A1. The OnLookup triggers are declared and the handler never invokes them (the partner shape): the request page triggers of
    //     the base and of the extension run as on a base page without OnLookup, and the run follows.
    [Test]
    [HandlerFunctions('LkSetOkHandler')]
    procedure Run_BaseOnLookupDeclared_NotInvoked_OK()
    begin
        Seed();
        Report.Run(Report::"LT ORB Lookup Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base open base=0;ext open opened=No max=0 base=1 pick=[] set=0;open: max=[4] base=[1] pick=[] set=[0];ext validate max=12;set: max=[12] base=[1] pick=[] set=[0];ext queryclose action=OK;base close base=1 pick=[] set=0;ext close opened=Yes max=12 base=1 pick=[] set=0;base PreReport base=1 pick=[] set=0;ext PreReport opened=Yes max=12 base=1 pick=[] set=0;ext BeforePreDataItem opened=Yes max=12 base=1 pick=[] set=0;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure LkSetOkHandler(var RP: TestRequestPage "LT ORB Lookup Base")
    begin
        LkControls(RP, 'open');
        RP.LkExtMaxCtl.SetValue(12);
        LkControls(RP, 'set');
        RP.OK().Invoke();
    end;

    // A2. Lookup() on the base field whose OnLookup answers true with a new Text: the base OnValidate and the extension's
    //     OnAfterValidate run with the new value, and it reaches the run.
    [Test]
    [HandlerFunctions('LkPickOkHandler')]
    procedure Run_BaseOnLookupAnswersTrue_OK()
    begin
        Seed();
        Report.Run(Report::"LT ORB Lookup Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base open base=0;ext open opened=No max=0 base=1 pick=[] set=0;base lookup pick text=[];base validate pick=P7;ext aftervalidate pick=P7;looked: max=[4] base=[1] pick=[P7] set=[0];ext queryclose action=OK;base close base=1 pick=[P7] set=0;ext close opened=Yes max=4 base=1 pick=[P7] set=0;base PreReport base=1 pick=[P7] set=0;ext PreReport opened=Yes max=4 base=1 pick=[P7] set=0;ext BeforePreDataItem opened=Yes max=4 base=1 pick=[P7] set=0;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure LkPickOkHandler(var RP: TestRequestPage "LT ORB Lookup Base")
    begin
        RP.LkPickCtl.Lookup();
        LkControls(RP, 'looked');
        RP.OK().Invoke();
    end;

    // A3. Lookup() on the base field whose OnLookup sets its variable and answers false (no RequestOptionsPage.Update, unlike
    //     PRRequestPageUpdate.al).
    [Test]
    [HandlerFunctions('LkSetLookupOkHandler')]
    procedure Run_BaseOnLookupAnswersFalse_OK()
    begin
        Seed();
        Report.Run(Report::"LT ORB Lookup Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base open base=0;ext open opened=No max=0 base=1 pick=[] set=0;base lookup set text=[0];looked: max=[4] base=[1] pick=[] set=[5];ext queryclose action=OK;base close base=1 pick=[] set=5;ext close opened=Yes max=4 base=1 pick=[] set=5;base PreReport base=1 pick=[] set=5;ext PreReport opened=Yes max=4 base=1 pick=[] set=5;ext BeforePreDataItem opened=Yes max=4 base=1 pick=[] set=5;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure LkSetLookupOkHandler(var RP: TestRequestPage "LT ORB Lookup Base")
    begin
        RP.LkSetCtl.Lookup();
        LkControls(RP, 'looked');
        RP.OK().Invoke();
    end;

    // A4. Lookup() on the field that answers true, then Cancel: the lookup and validate triggers and the close triggers, no run.
    [Test]
    [HandlerFunctions('LkPickCancelHandler')]
    procedure Run_BaseOnLookupAnswersTrue_Cancel()
    begin
        Seed();
        Report.Run(Report::"LT ORB Lookup Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base open base=0;ext open opened=No max=0 base=1 pick=[] set=0;base lookup pick text=[];base validate pick=P7;ext aftervalidate pick=P7;ext queryclose action=Cancel;base close base=1 pick=[P7] set=0;ext close opened=Yes max=4 base=1 pick=[P7] set=0;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure LkPickCancelHandler(var RP: TestRequestPage "LT ORB Lookup Base")
    begin
        RP.LkPickCtl.Lookup();
        RP.Cancel().Invoke();
    end;

    // A5. Report.RunRequestPage with Lookup() on the field that answers true: the parameters text holds the looked-up value.
    [Test]
    [HandlerFunctions('LkPickOkHandler')]
    procedure RunRequestPage_BaseOnLookupAnswersTrue_ParametersText()
    var
        Parameters: Text;
    begin
        Seed();
        Parameters := Report.RunRequestPage(Report::"LT ORB Lookup Base");
        Observer.Observe('options', Dataset.Between(Parameters, '<Options>', '</Options>'));
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('options', '<Field name="BaseVal">1</Field><Field name="PickVal">P7</Field><Field name="SetVal">0</Field><Field name="ExtMax">4</Field>');
        Observer.Expect('log', 'base open base=0;ext open opened=No max=0 base=1 pick=[] set=0;base lookup pick text=[];base validate pick=P7;ext aftervalidate pick=P7;looked: max=[4] base=[1] pick=[P7] set=[0];ext queryclose action=OK;base close base=1 pick=[P7] set=0;ext close opened=Yes max=4 base=1 pick=[P7] set=0;');
        Observer.Verify();
    end;

    // A6. Report.Execute with a parameter string and no page: the open and close triggers run (as cell 13 of codeunit 97205), no
    //     OnLookup runs.
    [Test]
    procedure Execute_NoPage_BaseOnLookupDeclared()
    begin
        Seed();
        Report.Execute(Report::"LT ORB Lookup Base", EmptyParameters('LT ORB Lookup Base', Report::"LT ORB Lookup Base"));
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base open base=0;ext open opened=No max=0 base=1 pick=[] set=0;base close base=1 pick=[] set=0;ext close opened=Yes max=4 base=1 pick=[] set=0;base PreReport base=1 pick=[] set=0;ext PreReport opened=Yes max=4 base=1 pick=[] set=0;ext BeforePreDataItem opened=Yes max=4 base=1 pick=[] set=0;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;

    // ---- B. The base request page OnOpenPage raises an integration event ----

    // B1. No subscriber: the event changes nothing, the extension's OnOpenPage runs after the whole base OnOpenPage.
    [Test]
    [HandlerFunctions('EvOkHandler')]
    procedure Run_BaseOnOpenPageRaisesEvent_NoSubscriber_OK()
    begin
        Seed();
        Report.Run(Report::"LT ORB Event Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base open base=0;base opened base=1 handled=No;ext open opened=No max=0 base=1;open: max=[4] base=[1];ext queryclose action=OK;base close base=1;ext close opened=Yes max=4 base=1;base PreReport base=1;ext PreReport opened=Yes max=4 base=1;ext BeforePreDataItem opened=Yes max=4 base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure EvOkHandler(var RP: TestRequestPage "LT ORB Event Base")
    begin
        EvControls(RP, 'open');
        RP.OK().Invoke();
    end;

    // B2. A bound subscriber writes both var parameters: the base OnOpenPage goes on with them, the extension's OnOpenPage and the
    //     controls see the result; the handler then sets a control of the extension and of the base.
    [Test]
    [HandlerFunctions('EvSetHandler')]
    procedure Run_BaseOnOpenPageRaisesEvent_SubscriberWritesVars_OK()
    var
        Subs: Codeunit "LT ORB RpExt Subs";
    begin
        Seed();
        BindSubscription(Subs);
        Report.Run(Report::"LT ORB Event Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base open base=0;sub open base=1 handled=No;base opened base=107 handled=Yes;ext open opened=No max=0 base=107;open: max=[4] base=[107];ext validate max=12;ext aftervalidate base=3;set: max=[12] base=[3];ext queryclose action=OK;base close base=3;ext close opened=Yes max=12 base=3;base PreReport base=3;ext PreReport opened=Yes max=12 base=3;ext BeforePreDataItem opened=Yes max=12 base=3;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure EvSetHandler(var RP: TestRequestPage "LT ORB Event Base")
    begin
        EvControls(RP, 'open');
        RP.EvExtMaxCtl.SetValue(12);
        RP.EvBaseCtl.SetValue(3);
        EvControls(RP, 'set');
        RP.OK().Invoke();
    end;

    // B3. A bound subscriber, Cancel: the open and close triggers with the subscriber's values, no run.
    [Test]
    [HandlerFunctions('EvCancelHandler')]
    procedure Run_BaseOnOpenPageRaisesEvent_Subscriber_Cancel()
    var
        Subs: Codeunit "LT ORB RpExt Subs";
    begin
        Seed();
        BindSubscription(Subs);
        Report.Run(Report::"LT ORB Event Base");
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base open base=0;sub open base=1 handled=No;base opened base=107 handled=Yes;ext open opened=No max=0 base=107;ext queryclose action=Cancel;base close base=107;ext close opened=Yes max=4 base=107;');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure EvCancelHandler(var RP: TestRequestPage "LT ORB Event Base")
    begin
        RP.Cancel().Invoke();
    end;

    // B4. Report.RunRequestPage with a bound subscriber: the parameters text holds what the subscriber wrote.
    [Test]
    [HandlerFunctions('EvOkHandler')]
    procedure RunRequestPage_BaseOnOpenPageRaisesEvent_Subscriber_ParametersText()
    var
        Subs: Codeunit "LT ORB RpExt Subs";
        Parameters: Text;
    begin
        Seed();
        BindSubscription(Subs);
        Parameters := Report.RunRequestPage(Report::"LT ORB Event Base");
        Observer.Observe('options', Dataset.Between(Parameters, '<Options>', '</Options>'));
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('options', '<Field name="BaseVal">107</Field><Field name="ExtMax">4</Field>');
        Observer.Expect('log', 'base open base=0;sub open base=1 handled=No;base opened base=107 handled=Yes;ext open opened=No max=0 base=107;open: max=[4] base=[107];ext queryclose action=OK;base close base=107;ext close opened=Yes max=4 base=107;');
        Observer.Verify();
    end;

    // B5. Report.Execute with a parameter string and no page, a bound subscriber: the request page triggers still run (as cell 13
    //     of codeunit 97205), so the event is raised and the subscriber's values reach the run.
    [Test]
    procedure Execute_NoPage_BaseOnOpenPageRaisesEvent_Subscriber()
    var
        Subs: Codeunit "LT ORB RpExt Subs";
    begin
        Seed();
        BindSubscription(Subs);
        Report.Execute(Report::"LT ORB Event Base", EmptyParameters('LT ORB Event Base', Report::"LT ORB Event Base"));
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base open base=0;sub open base=1 handled=No;base opened base=107 handled=Yes;ext open opened=No max=0 base=107;base close base=107;ext close opened=Yes max=4 base=107;base PreReport base=107;ext PreReport opened=Yes max=4 base=107;ext BeforePreDataItem opened=Yes max=4 base=107;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;

    // B6. Report.Run with UseRequestPage false, a bound subscriber: no request page trigger runs (as cell 14 of codeunit 97205), so
    //     the event is not raised.
    [Test]
    procedure Run_WithoutRequestPage_BaseOnOpenPageEventNotRaised()
    var
        Subs: Codeunit "LT ORB RpExt Subs";
    begin
        Seed();
        BindSubscription(Subs);
        Report.Run(Report::"LT ORB Event Base", false);
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base PreReport base=0;ext PreReport opened=No max=0 base=0;ext BeforePreDataItem opened=No max=0 base=0;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;

    // ---- C. A static subscriber of the base OnOpenPage event (follow-up of corpus PR 2019) ----

    // C1. The static subscriber writes both var parameters, Run with OK: as B2 without the handler's SetValue.
    [Test]
    [HandlerFunctions('EvOkHandler')]
    procedure Run_BaseOnOpenPageRaisesEvent_StaticSubscriber_OK()
    begin
        Seed();
        ExtLog.SetStatic(true);
        Report.Run(Report::"LT ORB Event Base");
        ExtLog.SetStatic(false);
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base open base=0;static open base=1 handled=No;base opened base=109 handled=Yes;ext open opened=No max=0 base=109;open: max=[4] base=[109];ext queryclose action=OK;base close base=109;ext close opened=Yes max=4 base=109;base PreReport base=109;ext PreReport opened=Yes max=4 base=109;ext BeforePreDataItem opened=Yes max=4 base=109;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;

    // C2. Report.Execute with a parameter string and no page, the static subscriber: as B5.
    [Test]
    procedure Execute_NoPage_BaseOnOpenPageRaisesEvent_StaticSubscriber()
    begin
        Seed();
        ExtLog.SetStatic(true);
        Report.Execute(Report::"LT ORB Event Base", EmptyParameters('LT ORB Event Base', Report::"LT ORB Event Base"));
        ExtLog.SetStatic(false);
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base open base=0;static open base=1 handled=No;base opened base=109 handled=Yes;ext open opened=No max=0 base=109;base close base=109;ext close opened=Yes max=4 base=109;base PreReport base=109;ext PreReport opened=Yes max=4 base=109;ext BeforePreDataItem opened=Yes max=4 base=109;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;

    // C3. Report.Run with UseRequestPage false, the static subscriber: as B6, the event is not raised.
    [Test]
    procedure Run_WithoutRequestPage_BaseOnOpenPageEventNotRaised_StaticSubscriber()
    begin
        Seed();
        ExtLog.SetStatic(true);
        Report.Run(Report::"LT ORB Event Base", false);
        ExtLog.SetStatic(false);
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base PreReport base=0;ext PreReport opened=No max=0 base=0;ext BeforePreDataItem opened=No max=0 base=0;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;

    // C4. The static and the bound subscriber together, Run with OK: the bound one runs first, the static one reads its values.
    [Test]
    [HandlerFunctions('EvOkHandler')]
    procedure Run_BaseOnOpenPageRaisesEvent_StaticAndBoundSubscriber_OK()
    var
        Subs: Codeunit "LT ORB RpExt Subs";
    begin
        Seed();
        ExtLog.SetStatic(true);
        BindSubscription(Subs);
        Report.Run(Report::"LT ORB Event Base");
        ExtLog.SetStatic(false);
        Observer.Observe('log', ExtLog.Take());
        Observer.Expect('log', 'base open base=0;sub open base=1 handled=No;static open base=7 handled=Yes;base opened base=109 handled=Yes;ext open opened=No max=0 base=109;open: max=[4] base=[109];ext queryclose action=OK;base close base=109;ext close opened=Yes max=4 base=109;base PreReport base=109;ext PreReport opened=Yes max=4 base=109;ext BeforePreDataItem opened=Yes max=4 base=109;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;
}
