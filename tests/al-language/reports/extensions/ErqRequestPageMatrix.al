// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 88211 to 88243
// local object: the reports, extensions, subscribers and the log below are under test.
// Probe (al-runner issue 10580, issue 6924): the request page of a reportextension that changes the run, as a matrix of the steps that
//   W3RpExtRequestPage.al (cells 8 to 19) and RpExtBaseLookupAndEvent.al do not measure. Each test logs the order of the triggers and the values they saw.
//   Rows: OnQueryClosePage answering false (base, extension, both; OK and Cancel; handler that closes again or leaves); an error in the OnOpenPage,
//   OnQueryClosePage or OnClosePage of the extension (with a row inserted, with a row inserted and committed before the error); a handler that
//   leaves the page open or raises; a report variable run twice, cleared, or given an extension procedure between the runs; OnAfterGetCurrRecord,
//   OnLookup, OnAssistEdit, OnDrillDown on a control the extension adds, and an action; a report variable handed by var or by value to an event
//   subscriber that calls a procedure of the extension, then run by the caller. One extension and two extensions of one report. Base report in
//   another app than the extensions (ErqRequestPageXApp.al).
//   Compiler facts (must-not-compile): OnInit on the request page of a reportextension and OnAfterLookup in modify() are not valid triggers.
// singleinstance-shared-on-purpose: the log is one session-wide record that the reports and extensions write to; every test clears it (Reset in its setup) before it runs, so no test reads what another test codeunit left.
// BC versions: 27 to 29 (CI matrix). Measured on 27.5, 28.5 and 29.0: the same in every cell except one. BC 27.5 never runs the OnAfterGetCurrRecord
//   trigger of an extension on the request page (28.5 and 29.0 run it after the open and after Cancel, lookup and assist edit); the log
//   entries 'eN aftergetcurrrecord' are therefore under #if BC28PLUS. BC 28.0 was not measured.

codeunit 88211 "LT ERQ Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Flags: Dictionary of [Text, Boolean];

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

    procedure Flag(Name: Text; Value: Boolean)
    begin
        Flags.Set(Name, Value);
    end;

    procedure IsOn(Name: Text): Boolean
    begin
        if Flags.ContainsKey(Name) then
            exit(Flags.Get(Name));
        exit(false);
    end;

    procedure Reset()
    begin
        Entries := '';
        Clear(Flags);
    end;
}

table 88212 "LT ERQ Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}


report 88213 "LT ERQ1 Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(RowItem; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            trigger OnPreDataItem()
            begin
                Log.Add('base PreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base Row ' + Format(RowItem.Number));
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

                        trigger OnValidate()
                        begin
                            Log.Add('base validate ' + Format(BaseVal));
                        end;
                    }
                }
            }
        }

        actions
        {
            area(Processing)
            {
                action(BaseAct)
                {
                    ApplicationArea = All;

                    trigger OnAction()
                    begin
                        Log.Add('base action');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('base open base=' + Format(BaseVal));
            BaseVal := 1;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('base queryclose ' + Format(CloseAction));
            exit(not Log.IsOn('base:false' + Format(CloseAction)));
        end;

        trigger OnClosePage()
        begin
            Log.Add('base close base=' + Format(BaseVal));
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('base PreReport base=' + Format(BaseVal));
    end;

    trigger OnPostReport()
    begin
        Log.Add('base PostReport');
    end;

    protected var
        BaseVal: Integer;

    var
        Log: Codeunit "LT ERQ Log";
}


reportextension 88214 "LT ERQ1 Ext1" extends "LT ERQ1 Base"
{
    dataset
    {
        modify(RowItem)
        {
            trigger OnBeforePreDataItem()
            begin
                Read('e1 BeforePreDataItem');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(Ext1Opts)
                {
                    field(Ext1Ctl; ExtVal1)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Log.Add('e1 validate ' + Format(ExtVal1));
                            Touch('Valid');
                        end;
                    }
                    field(Ext1Lk; LkVal1)
                    {
                        ApplicationArea = All;

                        trigger OnLookup(var Text: Text): Boolean
                        begin
                            Log.Add('e1 lookup');
                            if Log.IsOn('e1:lookupTrue') then begin
                                Text := 'picked';
                                exit(true);
                            end;
                            LkVal1 := 'set-in-lookup';
                            exit(false);
                        end;
                    }
                    field(Ext1As; AsVal1)
                    {
                        ApplicationArea = All;
                        AssistEdit = true;

                        trigger OnAssistEdit()
                        begin
                            Log.Add('e1 assistedit');
                            AsVal1 := 'set-in-assist';
                        end;
                    }
                    field(Ext1Dd; DdVal1)
                    {
                        ApplicationArea = All;

                        trigger OnDrillDown()
                        begin
                            Log.Add('e1 drilldown');
                        end;
                    }
                }
            }
            modify(BaseCtl)
            {
                trigger OnAfterValidate()
                begin
                    Log.Add('e1 aftervalidate base=' + Format(BaseVal));
                end;
            }
        }

        actions
        {
            addlast(Processing)
            {
                action(Ext1Act)
                {
                    ApplicationArea = All;

                    trigger OnAction()
                    begin
                        Log.Add('e1 action');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Read('e1 open');
            Opened1 := true;
            Touch('Open');
        end;

        trigger OnAfterGetCurrRecord()
        begin
            Log.Add('e1 aftergetcurrrecord');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Read('e1 queryclose ' + Format(CloseAction));
            Touch('Query');
            exit(not Log.IsOn('e1:false' + Format(CloseAction)));
        end;

        trigger OnClosePage()
        begin
            Read('e1 close');
            Touch('Close');
        end;
    }

    trigger OnPreReport()
    begin
        Read('e1 PreReport');
    end;

    procedure SetExt1Value(NewVal: Integer)
    begin
        ExtVal1 := NewVal;
        Explicit1 := true;
        Log.Add('e1 set explicit ' + Format(NewVal));
    end;

    local procedure Read(Where: Text)
    begin
        Log.Add(Where + ' opened=' + Format(Opened1) + ' ext=' + Format(ExtVal1) + ' explicit=' + Format(Explicit1) + ' base=' + Format(BaseVal));
    end;

    local procedure Touch(Where: Text)
    var
        Row: Record "LT ERQ Row";
    begin
        if Log.IsOn('e1:ins' + Where) then begin
            Row.Id := Row.Count() + 1;
            Row.Insert();
        end;
        if Log.IsOn('e1:commit' + Where) then
            Commit();
        if Log.IsOn('e1:err' + Where) then
            Error('e1 error in ' + Where);
    end;

    protected var
        ExtVal1: Integer;
        LkVal1: Text[30];
        AsVal1: Text[30];
        DdVal1: Text[30];
        Opened1: Boolean;
        Explicit1: Boolean;

    var
        Log: Codeunit "LT ERQ Log";
}


codeunit 88220 "LT ERQ1 Query"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT ERQ Log";
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Row: Record "LT ERQ Row";
    begin
        Row.DeleteAll();
        Commit();
        Log.Reset();
    end;

    local procedure ObserveLogAndRows()
    var
        Row: Record "LT ERQ Row";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Format(Row.Count()));
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.Run(Report::"LT ERQ1 Base");
    end;

    [TryFunction]
    local procedure TryRunRequestPage()
    var
        Parameters: Text;
    begin
        Parameters := Report.RunRequestPage(Report::"LT ERQ1 Base");
        if Parameters = '' then
            Log.Add('parameters=empty')
        else
            Log.Add('parameters=' + CopyStr(Parameters, StrPos(Parameters, '<Options>'), StrPos(Parameters, '</Options>') - StrPos(Parameters, '<Options>')));
    end;

    [TryFunction]
    local procedure TryRunModal(var Rep: Report "LT ERQ1 Base")
    begin
        Rep.RunModal();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Query_AllTrue_OK()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure N1_Query_AllTrue_Cancel()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];e1 aftergetcurrrecord;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after Cancel;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after Cancel;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Query_Ext1False_OK_HandlerOk()
    begin
        Seed();
        Log.Flag('e1:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOkThenCancel')]
    procedure N1_Query_Ext1False_OK_HandlerOkThenCancel()
    begin
        Seed();
        Log.Flag('e1:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;e1 aftergetcurrrecord;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after Cancel;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after Cancel;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOkThenOk')]
    procedure N1_Query_Ext1False_OK_HandlerOkThenOk()
    begin
        Seed();
        Log.Flag('e1:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK 2;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK 2;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure N1_Query_Ext1False_Cancel_HandlerCancel()
    begin
        Seed();
        Log.Flag('e1:falseCancel', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];e1 aftergetcurrrecord;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;h after Cancel;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;h after Cancel;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Query_Ext1False_OK_RunRequestPage()
    begin
        Seed();
        Log.Flag('e1:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunRequestPage()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;parameters=empty;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;parameters=empty;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HLeave')]
    procedure N1_Query_Ext1False_OK_HandlerLeaves()
    begin
        Seed();
        Log.Flag('e1:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];h leave;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];h leave;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Query_BaseFalse_OK()
    begin
        Seed();
        Log.Flag('base:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOkThenCancel')]
    procedure N1_Query_BaseFalse_OK_HandlerOkThenCancel()
    begin
        Seed();
        Log.Flag('base:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;e1 aftergetcurrrecord;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after Cancel;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after Cancel;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure N1_Query_BaseFalse_Cancel()
    begin
        Seed();
        Log.Flag('base:falseCancel', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];e1 aftergetcurrrecord;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;h after Cancel;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;h after Cancel;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOkThenCancel')]
    procedure N1_Query_BaseAndExt1False_OK_HandlerOkThenCancel()
    begin
        Seed();
        Log.Flag('base:falseOK', true);
        Log.Flag('e1:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;e1 aftergetcurrrecord;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after Cancel;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after Cancel;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    local procedure Show(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Log.Add('h ext1=[' + RP.Ext1Ctl.Value() + ']');
        Log.Add('h base=[' + RP.BaseCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure HOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HCancel(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HSetOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.Ext1Ctl.SetValue(11);
        RP.BaseCtl.SetValue(5);
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HLeave(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        Log.Add('h leave');
    end;

    [RequestPageHandler]
    procedure HRaise(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        Log.Add('h raise');
        Error('handler raised');
    end;

    [RequestPageHandler]
    procedure HOkThenCancel(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HOkThenOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.OK().Invoke();
        Log.Add('h after OK 2');
    end;
}


codeunit 88221 "LT ERQ1 Error"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT ERQ Log";
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Row: Record "LT ERQ Row";
    begin
        Row.DeleteAll();
        Commit();
        Log.Reset();
    end;

    local procedure ObserveLogAndRows()
    var
        Row: Record "LT ERQ Row";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Format(Row.Count()));
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.Run(Report::"LT ERQ1 Base");
    end;

    [TryFunction]
    local procedure TryRunRequestPage()
    var
        Parameters: Text;
    begin
        Parameters := Report.RunRequestPage(Report::"LT ERQ1 Base");
        if Parameters = '' then
            Log.Add('parameters=empty')
        else
            Log.Add('parameters=' + CopyStr(Parameters, StrPos(Parameters, '<Options>'), StrPos(Parameters, '</Options>') - StrPos(Parameters, '<Options>')));
    end;

    [TryFunction]
    local procedure TryRunModal(var Rep: Report "LT ERQ1 Base")
    begin
        Rep.RunModal();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Err_Ext1_ErrorOpen_OK()
    begin
        Seed();
        Log.Flag('e1:errOpen', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ1 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'e1 error in Open');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Err_Ext1_ErrorOpen_OK_Inserted()
    begin
        Seed();
        Log.Flag('e1:errOpen', true);
        Log.Flag('e1:insOpen', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ1 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'e1 error in Open');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Err_Ext1_ErrorOpen_OK_InsertedCommitted()
    begin
        Seed();
        Log.Flag('e1:errOpen', true);
        Log.Flag('e1:insOpen', true);
        Log.Flag('e1:commitOpen', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ1 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'e1 error in Open');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Err_Ext1_ErrorQuery_OK()
    begin
        Seed();
        Log.Flag('e1:errQuery', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ1 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'Unhandled UI: Message e1 error in Query');
        Observer.Expect('run|code', 'TestWrapped:MissingUIHandler');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Err_Ext1_ErrorQuery_OK_Inserted()
    begin
        Seed();
        Log.Flag('e1:errQuery', true);
        Log.Flag('e1:insQuery', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ1 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'Unhandled UI: Message e1 error in Query');
        Observer.Expect('run|code', 'TestWrapped:MissingUIHandler');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Err_Ext1_ErrorQuery_OK_InsertedCommitted()
    begin
        Seed();
        Log.Flag('e1:errQuery', true);
        Log.Flag('e1:insQuery', true);
        Log.Flag('e1:commitQuery', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ1 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'Unhandled UI: Message e1 error in Query');
        Observer.Expect('run|code', 'TestWrapped:MissingUIHandler');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Err_Ext1_ErrorClose_OK()
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ1 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e1 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Err_Ext1_ErrorClose_OK_Inserted()
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        Log.Flag('e1:insClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ1 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e1 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Err_Ext1_ErrorClose_OK_InsertedCommitted()
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        Log.Flag('e1:insClose', true);
        Log.Flag('e1:commitClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ1 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e1 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure N1_Err_Ext1_ErrorQuery_Cancel()
    begin
        Seed();
        Log.Flag('e1:errQuery', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ1 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'Unhandled UI: Message e1 error in Query');
        Observer.Expect('run|code', 'TestWrapped:MissingUIHandler');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];e1 aftergetcurrrecord;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure N1_Err_Ext1_ErrorClose_Cancel()
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ1 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e1 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];e1 aftergetcurrrecord;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Err_Ext1_ErrorOpen_RunRequestPage()
    var
        Parameters: Text;
    begin
        Seed();
        Log.Flag('e1:errOpen', true);
        ClearLastError();
        asserterror Parameters := Report.RunRequestPage(Report::"LT ERQ1 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'e1 error in Open');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Err_Ext1_ErrorClose_OK_RunRequestPage()
    var
        Parameters: Text;
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        ClearLastError();
        asserterror Parameters := Report.RunRequestPage(Report::"LT ERQ1 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e1 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    local procedure Show(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Log.Add('h ext1=[' + RP.Ext1Ctl.Value() + ']');
        Log.Add('h base=[' + RP.BaseCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure HOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HCancel(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HSetOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.Ext1Ctl.SetValue(11);
        RP.BaseCtl.SetValue(5);
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HLeave(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        Log.Add('h leave');
    end;

    [RequestPageHandler]
    procedure HRaise(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        Log.Add('h raise');
        Error('handler raised');
    end;

    [RequestPageHandler]
    procedure HOkThenCancel(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HOkThenOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.OK().Invoke();
        Log.Add('h after OK 2');
    end;
}


codeunit 88222 "LT ERQ1 HandlerEnd"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT ERQ Log";
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Row: Record "LT ERQ Row";
    begin
        Row.DeleteAll();
        Commit();
        Log.Reset();
    end;

    local procedure ObserveLogAndRows()
    var
        Row: Record "LT ERQ Row";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Format(Row.Count()));
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.Run(Report::"LT ERQ1 Base");
    end;

    [TryFunction]
    local procedure TryRunRequestPage()
    var
        Parameters: Text;
    begin
        Parameters := Report.RunRequestPage(Report::"LT ERQ1 Base");
        if Parameters = '' then
            Log.Add('parameters=empty')
        else
            Log.Add('parameters=' + CopyStr(Parameters, StrPos(Parameters, '<Options>'), StrPos(Parameters, '</Options>') - StrPos(Parameters, '<Options>')));
    end;

    [TryFunction]
    local procedure TryRunModal(var Rep: Report "LT ERQ1 Base")
    begin
        Rep.RunModal();
    end;

    [Test]
    [HandlerFunctions('HLeave')]
    procedure N1_End_HandlerLeaves()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];h leave;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];h leave;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRaise')]
    procedure N1_End_HandlerRaises()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'handler raised');
        Observer.Expect('run|code', 'Dialog');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HLeave')]
    procedure N1_End_HandlerLeaves_RunRequestPage()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRunRequestPage()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];h leave;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;parameters=empty;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];h leave;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;parameters=empty;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRaise')]
    procedure N1_End_HandlerRaises_RunRequestPage()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRunRequestPage()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'handler raised');
        Observer.Expect('run|code', 'Dialog');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRaise')]
    procedure N1_End_HandlerRaises_Ext1CloseRaises()
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'handler raised');
        Observer.Expect('run|code', 'Dialog');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRaise')]
    procedure N1_End_HandlerRaises_Ext1QueryRaises()
    begin
        Seed();
        Log.Flag('e1:errQuery', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'handler raised');
        Observer.Expect('run|code', 'Dialog');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HLeave')]
    procedure N1_End_HandlerLeaves_Ext1CloseRaises()
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e1 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];h leave;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];h leave;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRaise')]
    procedure N1_End_HandlerRaises_Ext1CloseRaises_Inserted()
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        Log.Flag('e1:insClose', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'handler raised');
        Observer.Expect('run|code', 'Dialog');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    local procedure Show(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Log.Add('h ext1=[' + RP.Ext1Ctl.Value() + ']');
        Log.Add('h base=[' + RP.BaseCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure HOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HCancel(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HSetOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.Ext1Ctl.SetValue(11);
        RP.BaseCtl.SetValue(5);
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HLeave(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        Log.Add('h leave');
    end;

    [RequestPageHandler]
    procedure HRaise(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        Log.Add('h raise');
        Error('handler raised');
    end;

    [RequestPageHandler]
    procedure HOkThenCancel(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HOkThenOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.OK().Invoke();
        Log.Add('h after OK 2');
    end;
}


codeunit 88223 "LT ERQ1 Reuse"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT ERQ Log";
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Row: Record "LT ERQ Row";
    begin
        Row.DeleteAll();
        Commit();
        Log.Reset();
    end;

    local procedure ObserveLogAndRows()
    var
        Row: Record "LT ERQ Row";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Format(Row.Count()));
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.Run(Report::"LT ERQ1 Base");
    end;

    [TryFunction]
    local procedure TryRunRequestPage()
    var
        Parameters: Text;
    begin
        Parameters := Report.RunRequestPage(Report::"LT ERQ1 Base");
        if Parameters = '' then
            Log.Add('parameters=empty')
        else
            Log.Add('parameters=' + CopyStr(Parameters, StrPos(Parameters, '<Options>'), StrPos(Parameters, '</Options>') - StrPos(Parameters, '<Options>')));
    end;

    [TryFunction]
    local procedure TryRunModal(var Rep: Report "LT ERQ1 Base")
    begin
        Rep.RunModal();
    end;

    [Test]
    [HandlerFunctions('HSetOk')]
    procedure N1_Reuse_RunModalTwice_HandlerSetsOk()
    var
        Rep: Report "LT ERQ1 Base";
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok1', Format(TryRunModal(Rep)));
        Observer.ObserveError('run1');
        Log.Add('--- second run');
        Observer.Observe('ok2', Format(TryRunModal(Rep)));
        Observer.ObserveError('run2');
        ObserveLogAndRows();
        Observer.Expect('ok1', 'Yes');
        Observer.Expect('run1|text', '');
        Observer.Expect('run1|code', '');
        Observer.Expect('ok2', 'No');
        Observer.Expect('run2|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('run2|code', 'ObjectHasAlreadyBeenRun');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;e1 validate 11;base validate 5;e1 aftervalidate base=5;h ext1=[11];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;--- second run;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 validate 11;base validate 5;e1 aftervalidate base=5;h ext1=[11];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;--- second run;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Reuse_RunModalTwice_HandlerOk()
    var
        Rep: Report "LT ERQ1 Base";
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok1', Format(TryRunModal(Rep)));
        Observer.ObserveError('run1');
        Log.Add('--- second run');
        Observer.Observe('ok2', Format(TryRunModal(Rep)));
        Observer.ObserveError('run2');
        ObserveLogAndRows();
        Observer.Expect('ok1', 'Yes');
        Observer.Expect('run1|text', '');
        Observer.Expect('run1|code', '');
        Observer.Expect('ok2', 'No');
        Observer.Expect('run2|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('run2|code', 'ObjectHasAlreadyBeenRun');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;--- second run;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;--- second run;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HSetOk')]
    procedure N1_Reuse_RunModal_Clear_RunModal()
    var
        Rep: Report "LT ERQ1 Base";
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok1', Format(TryRunModal(Rep)));
        Observer.ObserveError('run1');
        Log.Add('--- clear');
        Clear(Rep);
        Observer.Observe('ok2', Format(TryRunModal(Rep)));
        Observer.ObserveError('run2');
        ObserveLogAndRows();
        Observer.Expect('ok1', 'Yes');
        Observer.Expect('run1|text', '');
        Observer.Expect('run1|code', '');
        Observer.Expect('ok2', 'Yes');
        Observer.Expect('run2|text', '');
        Observer.Expect('run2|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;e1 validate 11;base validate 5;e1 aftervalidate base=5;h ext1=[11];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;--- clear;base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;e1 validate 11;base validate 5;e1 aftervalidate base=5;h ext1=[11];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 validate 11;base validate 5;e1 aftervalidate base=5;h ext1=[11];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;--- clear;base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 validate 11;base validate 5;e1 aftervalidate base=5;h ext1=[11];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Reuse_RunModal_ExtProcedure_RunModal()
    var
        Rep: Report "LT ERQ1 Base";
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok1', Format(TryRunModal(Rep)));
        Observer.ObserveError('run1');
        Rep.SetExt1Value(7);
        Log.Add('--- second run');
        Observer.Observe('ok2', Format(TryRunModal(Rep)));
        Observer.ObserveError('run2');
        ObserveLogAndRows();
        Observer.Expect('ok1', 'Yes');
        Observer.Expect('run1|text', '');
        Observer.Expect('run1|code', '');
        Observer.Expect('ok2', 'No');
        Observer.Expect('run2|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('run2|code', 'ObjectHasAlreadyBeenRun');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;e1 set explicit 7;--- second run;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;e1 set explicit 7;--- second run;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Reuse_ExtProcedureFirst_RunModal()
    var
        Rep: Report "LT ERQ1 Base";
    begin
        Seed();
        Rep.SetExt1Value(7);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunModal(Rep)));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'e1 set explicit 7;base open base=0;e1 open opened=No ext=7 explicit=Yes base=1;e1 aftergetcurrrecord;h ext1=[7];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=7 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=7 explicit=Yes base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=7 explicit=Yes base=1;e1 BeforePreDataItem opened=Yes ext=7 explicit=Yes base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'e1 set explicit 7;base open base=0;e1 open opened=No ext=7 explicit=Yes base=1;h ext1=[7];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=7 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=7 explicit=Yes base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=7 explicit=Yes base=1;e1 BeforePreDataItem opened=Yes ext=7 explicit=Yes base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HSetOk')]
    procedure N1_Reuse_ReportRunTwice_HandlerSetsOk()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok1', Format(TryRun()));
        Observer.ObserveError('run1');
        Log.Add('--- second run');
        Observer.Observe('ok2', Format(TryRun()));
        Observer.ObserveError('run2');
        ObserveLogAndRows();
        Observer.Expect('ok1', 'Yes');
        Observer.Expect('run1|text', '');
        Observer.Expect('run1|code', '');
        Observer.Expect('ok2', 'Yes');
        Observer.Expect('run2|text', '');
        Observer.Expect('run2|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;e1 validate 11;base validate 5;e1 aftervalidate base=5;h ext1=[11];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;--- second run;base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;e1 validate 11;base validate 5;e1 aftervalidate base=5;h ext1=[11];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 validate 11;base validate 5;e1 aftervalidate base=5;h ext1=[11];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;--- second run;base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 validate 11;base validate 5;e1 aftervalidate base=5;h ext1=[11];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    local procedure Show(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Log.Add('h ext1=[' + RP.Ext1Ctl.Value() + ']');
        Log.Add('h base=[' + RP.BaseCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure HOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HCancel(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HSetOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.Ext1Ctl.SetValue(11);
        RP.BaseCtl.SetValue(5);
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HLeave(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        Log.Add('h leave');
    end;

    [RequestPageHandler]
    procedure HRaise(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        Log.Add('h raise');
        Error('handler raised');
    end;

    [RequestPageHandler]
    procedure HOkThenCancel(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HOkThenOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.OK().Invoke();
        Log.Add('h after OK 2');
    end;
}


codeunit 88224 "LT ERQ1 Kinds"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT ERQ Log";
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Row: Record "LT ERQ Row";
    begin
        Row.DeleteAll();
        Commit();
        Log.Reset();
    end;

    local procedure ObserveLogAndRows()
    var
        Row: Record "LT ERQ Row";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Format(Row.Count()));
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.Run(Report::"LT ERQ1 Base");
    end;

    [TryFunction]
    local procedure TryRunRequestPage()
    var
        Parameters: Text;
    begin
        Parameters := Report.RunRequestPage(Report::"LT ERQ1 Base");
        if Parameters = '' then
            Log.Add('parameters=empty')
        else
            Log.Add('parameters=' + CopyStr(Parameters, StrPos(Parameters, '<Options>'), StrPos(Parameters, '</Options>') - StrPos(Parameters, '<Options>')));
    end;

    [TryFunction]
    local procedure TryRunModal(var Rep: Report "LT ERQ1 Base")
    begin
        Rep.RunModal();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Kind_AfterGetCurrRecord_OK()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HBaseAction')]
    procedure N1_Kind_Action_BaseAction_Invoked()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'The action with ID = n is not found on the page.');
        Observer.Expect('run|code', 'TestActionNotFound');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HLookup')]
    procedure N1_Kind_Lookup_AnswersTrue()
    begin
        Seed();
        Log.Flag('e1:lookupTrue', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;e1 lookup;h lookup value=[picked];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 lookup;h lookup value=[picked];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HLookup')]
    procedure N1_Kind_Lookup_AnswersFalse()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;e1 lookup;h lookup value=[set-in-lookup];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 lookup;h lookup value=[set-in-lookup];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HLookupCancel')]
    procedure N1_Kind_Lookup_AnswersTrue_Cancel()
    begin
        Seed();
        Log.Flag('e1:lookupTrue', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;e1 lookup;h lookup value=[picked];e1 aftergetcurrrecord;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 lookup;h lookup value=[picked];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HAssist')]
    procedure N1_Kind_AssistEdit()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;e1 assistedit;e1 aftergetcurrrecord;h assist value=[set-in-assist];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 assistedit;h assist value=[set-in-assist];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HDrill')]
    procedure N1_Kind_DrillDown()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;e1 drilldown;h drilldown done;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 drilldown;h drilldown done;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N1_Kind_DeclaredNotInvoked()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HLookup')]
    procedure N1_Kind_Lookup_RunRequestPage()
    begin
        Seed();
        Log.Flag('e1:lookupTrue', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunRequestPage()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;e1 lookup;h lookup value=[picked];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;parameters=<Options><Field name="BaseVal">1</Field><Field name="ExtVal1">0</Field><Field name="LkVal1">picked</Field><Field name="AsVal1" /><Field name="DdVal1" />;');
#else
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 lookup;h lookup value=[picked];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;parameters=<Options><Field name="BaseVal">1</Field><Field name="ExtVal1">0</Field><Field name="LkVal1">picked</Field><Field name="AsVal1" /><Field name="DdVal1" />;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    local procedure Show(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Log.Add('h ext1=[' + RP.Ext1Ctl.Value() + ']');
        Log.Add('h base=[' + RP.BaseCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure HOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HCancel(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HSetOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.Ext1Ctl.SetValue(11);
        RP.BaseCtl.SetValue(5);
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HLeave(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        Log.Add('h leave');
    end;

    [RequestPageHandler]
    procedure HRaise(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        Log.Add('h raise');
        Error('handler raised');
    end;

    [RequestPageHandler]
    procedure HOkThenCancel(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HOkThenOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.OK().Invoke();
        Log.Add('h after OK 2');
    end;

    [RequestPageHandler]
    procedure HBaseAction(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.BaseAct.Invoke();
        Log.Add('h after base action');
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HLookup(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.Ext1Lk.Lookup();
        Log.Add('h lookup value=[' + RP.Ext1Lk.Value() + ']');
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HLookupCancel(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.Ext1Lk.Lookup();
        Log.Add('h lookup value=[' + RP.Ext1Lk.Value() + ']');
        RP.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HAssist(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.Ext1As.AssistEdit();
        Log.Add('h assist value=[' + RP.Ext1As.Value() + ']');
        RP.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure HDrill(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.Ext1Dd.Drilldown();
        Log.Add('h drilldown done');
        RP.OK().Invoke();
    end;
}


report 88215 "LT ERQ2 Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(RowItem; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            trigger OnPreDataItem()
            begin
                Log.Add('base PreDataItem');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('base Row ' + Format(RowItem.Number));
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

                        trigger OnValidate()
                        begin
                            Log.Add('base validate ' + Format(BaseVal));
                        end;
                    }
                }
            }
        }

        actions
        {
            area(Processing)
            {
                action(BaseAct)
                {
                    ApplicationArea = All;

                    trigger OnAction()
                    begin
                        Log.Add('base action');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('base open base=' + Format(BaseVal));
            BaseVal := 1;
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('base queryclose ' + Format(CloseAction));
            exit(not Log.IsOn('base:false' + Format(CloseAction)));
        end;

        trigger OnClosePage()
        begin
            Log.Add('base close base=' + Format(BaseVal));
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('base PreReport base=' + Format(BaseVal));
    end;

    trigger OnPostReport()
    begin
        Log.Add('base PostReport');
    end;

    protected var
        BaseVal: Integer;

    var
        Log: Codeunit "LT ERQ Log";
}


reportextension 88216 "LT ERQ2 Ext1" extends "LT ERQ2 Base"
{
    dataset
    {
        modify(RowItem)
        {
            trigger OnBeforePreDataItem()
            begin
                Read('e1 BeforePreDataItem');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(Ext1Opts)
                {
                    field(Ext1Ctl; ExtVal1)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Log.Add('e1 validate ' + Format(ExtVal1));
                            Touch('Valid');
                        end;
                    }
                }
            }
            modify(BaseCtl)
            {
                trigger OnAfterValidate()
                begin
                    Log.Add('e1 aftervalidate base=' + Format(BaseVal));
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Read('e1 open');
            Opened1 := true;
            Touch('Open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Read('e1 queryclose ' + Format(CloseAction));
            Touch('Query');
            exit(not Log.IsOn('e1:false' + Format(CloseAction)));
        end;

        trigger OnClosePage()
        begin
            Read('e1 close');
            Touch('Close');
        end;
    }

    trigger OnPreReport()
    begin
        Read('e1 PreReport');
    end;

    procedure SetExt1Value(NewVal: Integer)
    begin
        ExtVal1 := NewVal;
        Explicit1 := true;
        Log.Add('e1 set explicit ' + Format(NewVal));
    end;

    local procedure Read(Where: Text)
    begin
        Log.Add(Where + ' opened=' + Format(Opened1) + ' ext=' + Format(ExtVal1) + ' explicit=' + Format(Explicit1) + ' base=' + Format(BaseVal));
    end;

    local procedure Touch(Where: Text)
    var
        Row: Record "LT ERQ Row";
    begin
        if Log.IsOn('e1:ins' + Where) then begin
            Row.Id := Row.Count() + 1;
            Row.Insert();
        end;
        if Log.IsOn('e1:commit' + Where) then
            Commit();
        if Log.IsOn('e1:err' + Where) then
            Error('e1 error in ' + Where);
    end;

    protected var
        ExtVal1: Integer;
        LkVal1: Text[30];
        AsVal1: Text[30];
        DdVal1: Text[30];
        Opened1: Boolean;
        Explicit1: Boolean;

    var
        Log: Codeunit "LT ERQ Log";
}


reportextension 88217 "LT ERQ2 Ext2" extends "LT ERQ2 Base"
{
    dataset
    {
        modify(RowItem)
        {
            trigger OnBeforePreDataItem()
            begin
                Read('e2 BeforePreDataItem');
            end;
        }
    }

    requestpage
    {
        layout
        {
            addfirst(Content)
            {
                group(Ext2Opts)
                {
                    field(Ext2Ctl; ExtVal2)
                    {
                        ApplicationArea = All;

                        trigger OnValidate()
                        begin
                            Log.Add('e2 validate ' + Format(ExtVal2));
                            Touch('Valid');
                        end;
                    }
                }
            }
            modify(BaseCtl)
            {
                trigger OnAfterValidate()
                begin
                    Log.Add('e2 aftervalidate base=' + Format(BaseVal));
                end;
            }
        }

        trigger OnOpenPage()
        begin
            Read('e2 open');
            Opened2 := true;
            Touch('Open');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Read('e2 queryclose ' + Format(CloseAction));
            Touch('Query');
            exit(not Log.IsOn('e2:false' + Format(CloseAction)));
        end;

        trigger OnClosePage()
        begin
            Read('e2 close');
            Touch('Close');
        end;
    }

    trigger OnPreReport()
    begin
        Read('e2 PreReport');
    end;

    procedure SetExt2Value(NewVal: Integer)
    begin
        ExtVal2 := NewVal;
        Explicit2 := true;
        Log.Add('e2 set explicit ' + Format(NewVal));
    end;

    local procedure Read(Where: Text)
    begin
        Log.Add(Where + ' opened=' + Format(Opened2) + ' ext=' + Format(ExtVal2) + ' explicit=' + Format(Explicit2) + ' base=' + Format(BaseVal));
    end;

    local procedure Touch(Where: Text)
    var
        Row: Record "LT ERQ Row";
    begin
        if Log.IsOn('e2:ins' + Where) then begin
            Row.Id := Row.Count() + 1;
            Row.Insert();
        end;
        if Log.IsOn('e2:commit' + Where) then
            Commit();
        if Log.IsOn('e2:err' + Where) then
            Error('e2 error in ' + Where);
    end;

    protected var
        ExtVal2: Integer;
        LkVal2: Text[30];
        AsVal2: Text[30];
        DdVal2: Text[30];
        Opened2: Boolean;
        Explicit2: Boolean;

    var
        Log: Codeunit "LT ERQ Log";
}


codeunit 88225 "LT ERQ2 Query"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT ERQ Log";
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Row: Record "LT ERQ Row";
    begin
        Row.DeleteAll();
        Commit();
        Log.Reset();
    end;

    local procedure ObserveLogAndRows()
    var
        Row: Record "LT ERQ Row";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Format(Row.Count()));
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.Run(Report::"LT ERQ2 Base");
    end;

    [TryFunction]
    local procedure TryRunRequestPage()
    var
        Parameters: Text;
    begin
        Parameters := Report.RunRequestPage(Report::"LT ERQ2 Base");
        if Parameters = '' then
            Log.Add('parameters=empty')
        else
            Log.Add('parameters=' + CopyStr(Parameters, StrPos(Parameters, '<Options>'), StrPos(Parameters, '</Options>') - StrPos(Parameters, '<Options>')));
    end;

    [TryFunction]
    local procedure TryRunModal(var Rep: Report "LT ERQ2 Base")
    begin
        Rep.RunModal();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Query_AllTrue_OK()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e2 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;e2 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure N2_Query_AllTrue_Cancel()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;h after Cancel;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Query_Ext1False_OK_HandlerOk()
    begin
        Seed();
        Log.Flag('e1:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOkThenCancel')]
    procedure N2_Query_Ext1False_OK_HandlerOkThenCancel()
    begin
        Seed();
        Log.Flag('e1:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;h after Cancel;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOkThenOk')]
    procedure N2_Query_Ext1False_OK_HandlerOkThenOk()
    begin
        Seed();
        Log.Flag('e1:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK 2;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure N2_Query_Ext1False_Cancel_HandlerCancel()
    begin
        Seed();
        Log.Flag('e1:falseCancel', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;h after Cancel;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e2 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;e2 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Query_Ext1False_OK_RunRequestPage()
    begin
        Seed();
        Log.Flag('e1:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunRequestPage()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;parameters=empty;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HLeave')]
    procedure N2_Query_Ext1False_OK_HandlerLeaves()
    begin
        Seed();
        Log.Flag('e1:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];h leave;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Query_Ext2False_OK_HandlerOk()
    begin
        Seed();
        Log.Flag('e2:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOkThenCancel')]
    procedure N2_Query_Ext2False_OK_HandlerOkThenCancel()
    begin
        Seed();
        Log.Flag('e2:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;h after Cancel;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOkThenOk')]
    procedure N2_Query_Ext2False_OK_HandlerOkThenOk()
    begin
        Seed();
        Log.Flag('e2:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK 2;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure N2_Query_Ext2False_Cancel_HandlerCancel()
    begin
        Seed();
        Log.Flag('e2:falseCancel', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;h after Cancel;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e2 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;e2 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Query_Ext2False_OK_RunRequestPage()
    begin
        Seed();
        Log.Flag('e2:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunRequestPage()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;parameters=empty;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HLeave')]
    procedure N2_Query_Ext2False_OK_HandlerLeaves()
    begin
        Seed();
        Log.Flag('e2:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];h leave;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Query_BaseFalse_OK()
    begin
        Seed();
        Log.Flag('base:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOkThenCancel')]
    procedure N2_Query_BaseFalse_OK_HandlerOkThenCancel()
    begin
        Seed();
        Log.Flag('base:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;h after Cancel;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure N2_Query_BaseFalse_Cancel()
    begin
        Seed();
        Log.Flag('base:falseCancel', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;h after Cancel;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e2 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;e2 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOkThenCancel')]
    procedure N2_Query_BaseAndExt1False_OK_HandlerOkThenCancel()
    begin
        Seed();
        Log.Flag('base:falseOK', true);
        Log.Flag('e1:falseOK', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', 'The page cannot be closed at this time.');
        Observer.Expect('run|code', 'FormCloseNotAllowed');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;h after OK;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;h after Cancel;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    local procedure Show(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Log.Add('h ext1=[' + RP.Ext1Ctl.Value() + ']');
        Log.Add('h ext2=[' + RP.Ext2Ctl.Value() + ']');
        Log.Add('h base=[' + RP.BaseCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure HOk(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HCancel(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HSetOk(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        RP.Ext1Ctl.SetValue(11);
        RP.Ext2Ctl.SetValue(21);
        RP.BaseCtl.SetValue(5);
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HLeave(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        Log.Add('h leave');
    end;

    [RequestPageHandler]
    procedure HRaise(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        Log.Add('h raise');
        Error('handler raised');
    end;

    [RequestPageHandler]
    procedure HOkThenCancel(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HOkThenOk(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.OK().Invoke();
        Log.Add('h after OK 2');
    end;
}


codeunit 88226 "LT ERQ2 Error"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT ERQ Log";
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Row: Record "LT ERQ Row";
    begin
        Row.DeleteAll();
        Commit();
        Log.Reset();
    end;

    local procedure ObserveLogAndRows()
    var
        Row: Record "LT ERQ Row";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Format(Row.Count()));
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.Run(Report::"LT ERQ2 Base");
    end;

    [TryFunction]
    local procedure TryRunRequestPage()
    var
        Parameters: Text;
    begin
        Parameters := Report.RunRequestPage(Report::"LT ERQ2 Base");
        if Parameters = '' then
            Log.Add('parameters=empty')
        else
            Log.Add('parameters=' + CopyStr(Parameters, StrPos(Parameters, '<Options>'), StrPos(Parameters, '</Options>') - StrPos(Parameters, '<Options>')));
    end;

    [TryFunction]
    local procedure TryRunModal(var Rep: Report "LT ERQ2 Base")
    begin
        Rep.RunModal();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext1_ErrorOpen_OK()
    begin
        Seed();
        Log.Flag('e1:errOpen', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'e1 error in Open');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext1_ErrorOpen_OK_Inserted()
    begin
        Seed();
        Log.Flag('e1:errOpen', true);
        Log.Flag('e1:insOpen', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'e1 error in Open');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext1_ErrorOpen_OK_InsertedCommitted()
    begin
        Seed();
        Log.Flag('e1:errOpen', true);
        Log.Flag('e1:insOpen', true);
        Log.Flag('e1:commitOpen', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'e1 error in Open');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext1_ErrorQuery_OK()
    begin
        Seed();
        Log.Flag('e1:errQuery', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'Unhandled UI: Message e1 error in Query');
        Observer.Expect('run|code', 'TestWrapped:MissingUIHandler');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext1_ErrorQuery_OK_Inserted()
    begin
        Seed();
        Log.Flag('e1:errQuery', true);
        Log.Flag('e1:insQuery', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'Unhandled UI: Message e1 error in Query');
        Observer.Expect('run|code', 'TestWrapped:MissingUIHandler');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext1_ErrorQuery_OK_InsertedCommitted()
    begin
        Seed();
        Log.Flag('e1:errQuery', true);
        Log.Flag('e1:insQuery', true);
        Log.Flag('e1:commitQuery', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'Unhandled UI: Message e1 error in Query');
        Observer.Expect('run|code', 'TestWrapped:MissingUIHandler');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext1_ErrorClose_OK()
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e1 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext1_ErrorClose_OK_Inserted()
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        Log.Flag('e1:insClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e1 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext1_ErrorClose_OK_InsertedCommitted()
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        Log.Flag('e1:insClose', true);
        Log.Flag('e1:commitClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e1 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure N2_Err_Ext1_ErrorQuery_Cancel()
    begin
        Seed();
        Log.Flag('e1:errQuery', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'Unhandled UI: Message e1 error in Query');
        Observer.Expect('run|code', 'TestWrapped:MissingUIHandler');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure N2_Err_Ext1_ErrorClose_Cancel()
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e1 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext1_ErrorOpen_RunRequestPage()
    var
        Parameters: Text;
    begin
        Seed();
        Log.Flag('e1:errOpen', true);
        ClearLastError();
        asserterror Parameters := Report.RunRequestPage(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'e1 error in Open');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext1_ErrorClose_OK_RunRequestPage()
    var
        Parameters: Text;
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        ClearLastError();
        asserterror Parameters := Report.RunRequestPage(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e1 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext2_ErrorOpen_OK()
    begin
        Seed();
        Log.Flag('e2:errOpen', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'e2 error in Open');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext2_ErrorOpen_OK_Inserted()
    begin
        Seed();
        Log.Flag('e2:errOpen', true);
        Log.Flag('e2:insOpen', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'e2 error in Open');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext2_ErrorOpen_OK_InsertedCommitted()
    begin
        Seed();
        Log.Flag('e2:errOpen', true);
        Log.Flag('e2:insOpen', true);
        Log.Flag('e2:commitOpen', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'e2 error in Open');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext2_ErrorQuery_OK()
    begin
        Seed();
        Log.Flag('e2:errQuery', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'Unhandled UI: Message e2 error in Query');
        Observer.Expect('run|code', 'TestWrapped:MissingUIHandler');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext2_ErrorQuery_OK_Inserted()
    begin
        Seed();
        Log.Flag('e2:errQuery', true);
        Log.Flag('e2:insQuery', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'Unhandled UI: Message e2 error in Query');
        Observer.Expect('run|code', 'TestWrapped:MissingUIHandler');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext2_ErrorQuery_OK_InsertedCommitted()
    begin
        Seed();
        Log.Flag('e2:errQuery', true);
        Log.Flag('e2:insQuery', true);
        Log.Flag('e2:commitQuery', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'Unhandled UI: Message e2 error in Query');
        Observer.Expect('run|code', 'TestWrapped:MissingUIHandler');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext2_ErrorClose_OK()
    begin
        Seed();
        Log.Flag('e2:errClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e2 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext2_ErrorClose_OK_Inserted()
    begin
        Seed();
        Log.Flag('e2:errClose', true);
        Log.Flag('e2:insClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e2 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext2_ErrorClose_OK_InsertedCommitted()
    begin
        Seed();
        Log.Flag('e2:errClose', true);
        Log.Flag('e2:insClose', true);
        Log.Flag('e2:commitClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e2 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure N2_Err_Ext2_ErrorQuery_Cancel()
    begin
        Seed();
        Log.Flag('e2:errQuery', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'Unhandled UI: Message e2 error in Query');
        Observer.Expect('run|code', 'TestWrapped:MissingUIHandler');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure N2_Err_Ext2_ErrorClose_Cancel()
    begin
        Seed();
        Log.Flag('e2:errClose', true);
        ClearLastError();
        asserterror Report.Run(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e2 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext2_ErrorOpen_RunRequestPage()
    var
        Parameters: Text;
    begin
        Seed();
        Log.Flag('e2:errOpen', true);
        ClearLastError();
        asserterror Parameters := Report.RunRequestPage(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'e2 error in Open');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Err_Ext2_ErrorClose_OK_RunRequestPage()
    var
        Parameters: Text;
    begin
        Seed();
        Log.Flag('e2:errClose', true);
        ClearLastError();
        asserterror Parameters := Report.RunRequestPage(Report::"LT ERQ2 Base");
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e2 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    local procedure Show(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Log.Add('h ext1=[' + RP.Ext1Ctl.Value() + ']');
        Log.Add('h ext2=[' + RP.Ext2Ctl.Value() + ']');
        Log.Add('h base=[' + RP.BaseCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure HOk(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HCancel(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HSetOk(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        RP.Ext1Ctl.SetValue(11);
        RP.Ext2Ctl.SetValue(21);
        RP.BaseCtl.SetValue(5);
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HLeave(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        Log.Add('h leave');
    end;

    [RequestPageHandler]
    procedure HRaise(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        Log.Add('h raise');
        Error('handler raised');
    end;

    [RequestPageHandler]
    procedure HOkThenCancel(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HOkThenOk(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.OK().Invoke();
        Log.Add('h after OK 2');
    end;
}


codeunit 88227 "LT ERQ2 HandlerEnd"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT ERQ Log";
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Row: Record "LT ERQ Row";
    begin
        Row.DeleteAll();
        Commit();
        Log.Reset();
    end;

    local procedure ObserveLogAndRows()
    var
        Row: Record "LT ERQ Row";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Format(Row.Count()));
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.Run(Report::"LT ERQ2 Base");
    end;

    [TryFunction]
    local procedure TryRunRequestPage()
    var
        Parameters: Text;
    begin
        Parameters := Report.RunRequestPage(Report::"LT ERQ2 Base");
        if Parameters = '' then
            Log.Add('parameters=empty')
        else
            Log.Add('parameters=' + CopyStr(Parameters, StrPos(Parameters, '<Options>'), StrPos(Parameters, '</Options>') - StrPos(Parameters, '<Options>')));
    end;

    [TryFunction]
    local procedure TryRunModal(var Rep: Report "LT ERQ2 Base")
    begin
        Rep.RunModal();
    end;

    [Test]
    [HandlerFunctions('HLeave')]
    procedure N2_End_HandlerLeaves()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];h leave;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRaise')]
    procedure N2_End_HandlerRaises()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'handler raised');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HLeave')]
    procedure N2_End_HandlerLeaves_RunRequestPage()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRunRequestPage()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];h leave;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;parameters=empty;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRaise')]
    procedure N2_End_HandlerRaises_RunRequestPage()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRunRequestPage()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'handler raised');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRaise')]
    procedure N2_End_HandlerRaises_Ext1CloseRaises()
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'handler raised');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRaise')]
    procedure N2_End_HandlerRaises_Ext1QueryRaises()
    begin
        Seed();
        Log.Flag('e1:errQuery', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'handler raised');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HLeave')]
    procedure N2_End_HandlerLeaves_Ext1CloseRaises()
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e1 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];h leave;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRaise')]
    procedure N2_End_HandlerRaises_Ext1CloseRaises_Inserted()
    begin
        Seed();
        Log.Flag('e1:errClose', true);
        Log.Flag('e1:insClose', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'handler raised');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRaise')]
    procedure N2_End_HandlerRaises_Ext2CloseRaises()
    begin
        Seed();
        Log.Flag('e2:errClose', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'handler raised');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRaise')]
    procedure N2_End_HandlerRaises_Ext2QueryRaises()
    begin
        Seed();
        Log.Flag('e2:errQuery', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'handler raised');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HLeave')]
    procedure N2_End_HandlerLeaves_Ext2CloseRaises()
    begin
        Seed();
        Log.Flag('e2:errClose', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e2 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];h leave;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HRaise')]
    procedure N2_End_HandlerRaises_Ext2CloseRaises_Inserted()
    begin
        Seed();
        Log.Flag('e2:errClose', true);
        Log.Flag('e2:insClose', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'handler raised');
        Observer.Expect('run|code', 'Dialog');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];h raise;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=0 explicit=No base=1;e2 queryclose Cancel opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    local procedure Show(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Log.Add('h ext1=[' + RP.Ext1Ctl.Value() + ']');
        Log.Add('h ext2=[' + RP.Ext2Ctl.Value() + ']');
        Log.Add('h base=[' + RP.BaseCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure HOk(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HCancel(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HSetOk(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        RP.Ext1Ctl.SetValue(11);
        RP.Ext2Ctl.SetValue(21);
        RP.BaseCtl.SetValue(5);
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HLeave(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        Log.Add('h leave');
    end;

    [RequestPageHandler]
    procedure HRaise(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        Log.Add('h raise');
        Error('handler raised');
    end;

    [RequestPageHandler]
    procedure HOkThenCancel(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HOkThenOk(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.OK().Invoke();
        Log.Add('h after OK 2');
    end;
}


codeunit 88228 "LT ERQ2 Reuse"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT ERQ Log";
        Observer: Codeunit "Probe Observer";

    local procedure Seed()
    var
        Row: Record "LT ERQ Row";
    begin
        Row.DeleteAll();
        Commit();
        Log.Reset();
    end;

    local procedure ObserveLogAndRows()
    var
        Row: Record "LT ERQ Row";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Format(Row.Count()));
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Report.Run(Report::"LT ERQ2 Base");
    end;

    [TryFunction]
    local procedure TryRunRequestPage()
    var
        Parameters: Text;
    begin
        Parameters := Report.RunRequestPage(Report::"LT ERQ2 Base");
        if Parameters = '' then
            Log.Add('parameters=empty')
        else
            Log.Add('parameters=' + CopyStr(Parameters, StrPos(Parameters, '<Options>'), StrPos(Parameters, '</Options>') - StrPos(Parameters, '<Options>')));
    end;

    [TryFunction]
    local procedure TryRunModal(var Rep: Report "LT ERQ2 Base")
    begin
        Rep.RunModal();
    end;

    [Test]
    [HandlerFunctions('HSetOk')]
    procedure N2_Reuse_RunModalTwice_HandlerSetsOk()
    var
        Rep: Report "LT ERQ2 Base";
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok1', Format(TryRunModal(Rep)));
        Observer.ObserveError('run1');
        Log.Add('--- second run');
        Observer.Observe('ok2', Format(TryRunModal(Rep)));
        Observer.ObserveError('run2');
        ObserveLogAndRows();
        Observer.Expect('ok1', 'Yes');
        Observer.Expect('run1|text', '');
        Observer.Expect('run1|code', '');
        Observer.Expect('ok2', 'No');
        Observer.Expect('run2|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('run2|code', 'ObjectHasAlreadyBeenRun');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;e1 validate 11;e2 validate 21;base validate 5;e1 aftervalidate base=5;e2 aftervalidate base=5;h ext1=[11];h ext2=[21];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;e2 queryclose OK opened=Yes ext=21 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;e2 close opened=Yes ext=21 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e2 PreReport opened=Yes ext=21 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;e2 BeforePreDataItem opened=Yes ext=21 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;--- second run;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Reuse_RunModalTwice_HandlerOk()
    var
        Rep: Report "LT ERQ2 Base";
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok1', Format(TryRunModal(Rep)));
        Observer.ObserveError('run1');
        Log.Add('--- second run');
        Observer.Observe('ok2', Format(TryRunModal(Rep)));
        Observer.ObserveError('run2');
        ObserveLogAndRows();
        Observer.Expect('ok1', 'Yes');
        Observer.Expect('run1|text', '');
        Observer.Expect('run1|code', '');
        Observer.Expect('ok2', 'No');
        Observer.Expect('run2|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('run2|code', 'ObjectHasAlreadyBeenRun');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e2 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;e2 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;--- second run;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HSetOk')]
    procedure N2_Reuse_RunModal_Clear_RunModal()
    var
        Rep: Report "LT ERQ2 Base";
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok1', Format(TryRunModal(Rep)));
        Observer.ObserveError('run1');
        Log.Add('--- clear');
        Clear(Rep);
        Observer.Observe('ok2', Format(TryRunModal(Rep)));
        Observer.ObserveError('run2');
        ObserveLogAndRows();
        Observer.Expect('ok1', 'Yes');
        Observer.Expect('run1|text', '');
        Observer.Expect('run1|code', '');
        Observer.Expect('ok2', 'Yes');
        Observer.Expect('run2|text', '');
        Observer.Expect('run2|code', '');
        Observer.Expect('rows', '0');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;e1 validate 11;e2 validate 21;base validate 5;e1 aftervalidate base=5;e2 aftervalidate base=5;h ext1=[11];h ext2=[21];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;e2 queryclose OK opened=Yes ext=21 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;e2 close opened=Yes ext=21 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e2 PreReport opened=Yes ext=21 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;e2 BeforePreDataItem opened=Yes ext=21 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;--- clear;base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;e1 validate 11;e2 validate 21;base validate 5;e1 aftervalidate base=5;e2 aftervalidate base=5;h ext1=[11];h ext2=[21];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;e2 queryclose OK opened=Yes ext=21 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;e2 close opened=Yes ext=21 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e2 PreReport opened=Yes ext=21 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;e2 BeforePreDataItem opened=Yes ext=21 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Reuse_RunModal_ExtProcedure_RunModal()
    var
        Rep: Report "LT ERQ2 Base";
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok1', Format(TryRunModal(Rep)));
        Observer.ObserveError('run1');
        Rep.SetExt1Value(7);
        Log.Add('--- second run');
        Observer.Observe('ok2', Format(TryRunModal(Rep)));
        Observer.ObserveError('run2');
        ObserveLogAndRows();
        Observer.Expect('ok1', 'Yes');
        Observer.Expect('run1|text', '');
        Observer.Expect('run1|code', '');
        Observer.Expect('ok2', 'No');
        Observer.Expect('run2|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('run2|code', 'ObjectHasAlreadyBeenRun');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[0];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;e2 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e2 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;e2 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;e1 set explicit 7;--- second run;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure N2_Reuse_ExtProcedureFirst_RunModal()
    var
        Rep: Report "LT ERQ2 Base";
    begin
        Seed();
        Rep.SetExt1Value(7);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunModal(Rep)));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
        Observer.Expect('log', 'e1 set explicit 7;base open base=0;e1 open opened=No ext=7 explicit=Yes base=1;e2 open opened=No ext=0 explicit=No base=1;h ext1=[7];h ext2=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=7 explicit=Yes base=1;e2 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=7 explicit=Yes base=1;e2 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=7 explicit=Yes base=1;e2 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=7 explicit=Yes base=1;e2 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HSetOk')]
    procedure N2_Reuse_ReportRunTwice_HandlerSetsOk()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok1', Format(TryRun()));
        Observer.ObserveError('run1');
        Log.Add('--- second run');
        Observer.Observe('ok2', Format(TryRun()));
        Observer.ObserveError('run2');
        ObserveLogAndRows();
        Observer.Expect('ok1', 'Yes');
        Observer.Expect('run1|text', '');
        Observer.Expect('run1|code', '');
        Observer.Expect('ok2', 'Yes');
        Observer.Expect('run2|text', '');
        Observer.Expect('run2|code', '');
        Observer.Expect('rows', '0');
        Observer.Expect('log', 'base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;e1 validate 11;e2 validate 21;base validate 5;e1 aftervalidate base=5;e2 aftervalidate base=5;h ext1=[11];h ext2=[21];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;e2 queryclose OK opened=Yes ext=21 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;e2 close opened=Yes ext=21 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e2 PreReport opened=Yes ext=21 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;e2 BeforePreDataItem opened=Yes ext=21 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;--- second run;base open base=0;e1 open opened=No ext=0 explicit=No base=1;e2 open opened=No ext=0 explicit=No base=1;e1 validate 11;e2 validate 21;base validate 5;e1 aftervalidate base=5;e2 aftervalidate base=5;h ext1=[11];h ext2=[21];h base=[5];base queryclose OK;e1 queryclose OK opened=Yes ext=11 explicit=No base=5;e2 queryclose OK opened=Yes ext=21 explicit=No base=5;base close base=5;e1 close opened=Yes ext=11 explicit=No base=5;e2 close opened=Yes ext=21 explicit=No base=5;h after OK;base PreReport base=5;e1 PreReport opened=Yes ext=11 explicit=No base=5;e2 PreReport opened=Yes ext=21 explicit=No base=5;e1 BeforePreDataItem opened=Yes ext=11 explicit=No base=5;e2 BeforePreDataItem opened=Yes ext=21 explicit=No base=5;base PreDataItem;base Row 1;base Row 2;base PostReport;');
        Observer.Verify();
    end;

    local procedure Show(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Log.Add('h ext1=[' + RP.Ext1Ctl.Value() + ']');
        Log.Add('h ext2=[' + RP.Ext2Ctl.Value() + ']');
        Log.Add('h base=[' + RP.BaseCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure HOk(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HCancel(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HSetOk(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        RP.Ext1Ctl.SetValue(11);
        RP.Ext2Ctl.SetValue(21);
        RP.BaseCtl.SetValue(5);
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HLeave(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        Log.Add('h leave');
    end;

    [RequestPageHandler]
    procedure HRaise(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        Show(RP);
        Log.Add('h raise');
        Error('handler raised');
    end;

    [RequestPageHandler]
    procedure HOkThenCancel(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HOkThenOk(var RP: TestRequestPage "LT ERQ2 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.OK().Invoke();
        Log.Add('h after OK 2');
    end;
}


codeunit 88218 "LT ERQ Caller"
{
    procedure RunWithEvent()
    var
        Rep: Report "LT ERQ1 Base";
    begin
        OnBeforeRun(Rep);
        Rep.RunModal();
    end;

    procedure RunWithEventByValue()
    var
        Rep: Report "LT ERQ1 Base";
    begin
        OnBeforeRunByValue(Rep);
        Rep.RunModal();
    end;

    procedure RunWithEventTwice()
    var
        Rep: Report "LT ERQ1 Base";
    begin
        OnBeforeRun(Rep);
        Rep.RunModal();
        OnBeforeRun(Rep);
        Rep.RunModal();
    end;

    procedure RunWithEventRun()
    var
        Rep: Report "LT ERQ1 Base";
    begin
        OnBeforeRun(Rep);
        Rep.Run();
    end;

    procedure RunWithEventRunRequestPage()
    var
        Rep: Report "LT ERQ1 Base";
        Parameters: Text;
    begin
        OnBeforeRun(Rep);
        Parameters := Rep.RunRequestPage();
    end;

    [IntegrationEvent(false, false)]
    procedure OnBeforeRun(var Rep: Report "LT ERQ1 Base")
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnBeforeRunByValue(Rep: Report "LT ERQ1 Base")
    begin
    end;
}

codeunit 88219 "LT ERQ Subs"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT ERQ Caller", 'OnBeforeRun', '', false, false)]
    local procedure OnBeforeRunSub(var Rep: Report "LT ERQ1 Base")
    begin
        Log.Add('sub OnBeforeRun');
        if Log.IsOn('sub:on') then
            Rep.SetExt1Value(42);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"LT ERQ Caller", 'OnBeforeRunByValue', '', false, false)]
    local procedure OnBeforeRunByValueSub(Rep: Report "LT ERQ1 Base")
    begin
        Log.Add('sub OnBeforeRunByValue');
        if Log.IsOn('sub:on') then
            Rep.SetExt1Value(42);
    end;

    var
        Log: Codeunit "LT ERQ Log";
}


codeunit 88230 "LT ERQ1 Transfer"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT ERQ Log";
        Observer: Codeunit "Probe Observer";
        Caller: Codeunit "LT ERQ Caller";

    local procedure Seed()
    var
        Row: Record "LT ERQ Row";
    begin
        Row.DeleteAll();
        Commit();
        Log.Reset();
    end;

    local procedure ObserveLogAndRows()
    var
        Row: Record "LT ERQ Row";
    begin
        Observer.Observe('log', Log.Take());
        Observer.Observe('rows', Format(Row.Count()));
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure Transfer_VarParameter_SubscriberCallsExtProcedure_RunModal()
    begin
        Seed();
        Log.Flag('sub:on', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunWithEvent()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'sub OnBeforeRun;e1 set explicit 42;base open base=0;e1 open opened=No ext=42 explicit=Yes base=1;e1 aftergetcurrrecord;h ext1=[42];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=42 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=42 explicit=Yes base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=42 explicit=Yes base=1;e1 BeforePreDataItem opened=Yes ext=42 explicit=Yes base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'sub OnBeforeRun;e1 set explicit 42;base open base=0;e1 open opened=No ext=42 explicit=Yes base=1;h ext1=[42];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=42 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=42 explicit=Yes base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=42 explicit=Yes base=1;e1 BeforePreDataItem opened=Yes ext=42 explicit=Yes base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure Transfer_VarParameter_SubscriberOff_RunModal()
    begin
        Seed();
        ClearLastError();
        Observer.Observe('ok', Format(TryRunWithEvent()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'sub OnBeforeRun;base open base=0;e1 open opened=No ext=0 explicit=No base=1;e1 aftergetcurrrecord;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'sub OnBeforeRun;base open base=0;e1 open opened=No ext=0 explicit=No base=1;h ext1=[0];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=0 explicit=No base=1;base close base=1;e1 close opened=Yes ext=0 explicit=No base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=0 explicit=No base=1;e1 BeforePreDataItem opened=Yes ext=0 explicit=No base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure Transfer_ValueParameter_SubscriberCallsExtProcedure_RunModal()
    begin
        Seed();
        Log.Flag('sub:on', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunWithEventByValue()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'sub OnBeforeRunByValue;e1 set explicit 42;base open base=0;e1 open opened=No ext=42 explicit=Yes base=1;e1 aftergetcurrrecord;h ext1=[42];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=42 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=42 explicit=Yes base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=42 explicit=Yes base=1;e1 BeforePreDataItem opened=Yes ext=42 explicit=Yes base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'sub OnBeforeRunByValue;e1 set explicit 42;base open base=0;e1 open opened=No ext=42 explicit=Yes base=1;h ext1=[42];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=42 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=42 explicit=Yes base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=42 explicit=Yes base=1;e1 BeforePreDataItem opened=Yes ext=42 explicit=Yes base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure Transfer_VarParameter_SubscriberCallsExtProcedure_EventTwice()
    begin
        Seed();
        Log.Flag('sub:on', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunWithEventTwice()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('run|code', 'ObjectHasAlreadyBeenRun');
#if BC28PLUS
        Observer.Expect('log', 'sub OnBeforeRun;e1 set explicit 42;base open base=0;e1 open opened=No ext=42 explicit=Yes base=1;e1 aftergetcurrrecord;h ext1=[42];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=42 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=42 explicit=Yes base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=42 explicit=Yes base=1;e1 BeforePreDataItem opened=Yes ext=42 explicit=Yes base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;sub OnBeforeRun;e1 set explicit 42;');
#else
        Observer.Expect('log', 'sub OnBeforeRun;e1 set explicit 42;base open base=0;e1 open opened=No ext=42 explicit=Yes base=1;h ext1=[42];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=42 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=42 explicit=Yes base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=42 explicit=Yes base=1;e1 BeforePreDataItem opened=Yes ext=42 explicit=Yes base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;sub OnBeforeRun;e1 set explicit 42;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure Transfer_VarParameter_SubscriberCallsExtProcedure_Run()
    begin
        Seed();
        Log.Flag('sub:on', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunWithEventRun()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'sub OnBeforeRun;e1 set explicit 42;base open base=0;e1 open opened=No ext=42 explicit=Yes base=1;e1 aftergetcurrrecord;h ext1=[42];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=42 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=42 explicit=Yes base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=42 explicit=Yes base=1;e1 BeforePreDataItem opened=Yes ext=42 explicit=Yes base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#else
        Observer.Expect('log', 'sub OnBeforeRun;e1 set explicit 42;base open base=0;e1 open opened=No ext=42 explicit=Yes base=1;h ext1=[42];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=42 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=42 explicit=Yes base=1;h after OK;base PreReport base=1;e1 PreReport opened=Yes ext=42 explicit=Yes base=1;e1 BeforePreDataItem opened=Yes ext=42 explicit=Yes base=1;base PreDataItem;base Row 1;base Row 2;base PostReport;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure Transfer_VarParameter_SubscriberCallsExtProcedure_RunRequestPage()
    begin
        Seed();
        Log.Flag('sub:on', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunWithEventRunRequestPage()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'sub OnBeforeRun;e1 set explicit 42;base open base=0;e1 open opened=No ext=42 explicit=Yes base=1;e1 aftergetcurrrecord;h ext1=[42];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=42 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=42 explicit=Yes base=1;h after OK;');
#else
        Observer.Expect('log', 'sub OnBeforeRun;e1 set explicit 42;base open base=0;e1 open opened=No ext=42 explicit=Yes base=1;h ext1=[42];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=42 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=42 explicit=Yes base=1;h after OK;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCancel')]
    procedure Transfer_VarParameter_SubscriberCallsExtProcedure_Cancel()
    begin
        Seed();
        Log.Flag('sub:on', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunWithEvent()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'Yes');
        Observer.Expect('run|text', '');
        Observer.Expect('run|code', '');
#if BC28PLUS
        Observer.Expect('log', 'sub OnBeforeRun;e1 set explicit 42;base open base=0;e1 open opened=No ext=42 explicit=Yes base=1;e1 aftergetcurrrecord;h ext1=[42];h base=[1];e1 aftergetcurrrecord;base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=42 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=42 explicit=Yes base=1;h after Cancel;');
#else
        Observer.Expect('log', 'sub OnBeforeRun;e1 set explicit 42;base open base=0;e1 open opened=No ext=42 explicit=Yes base=1;h ext1=[42];h base=[1];base queryclose Cancel;e1 queryclose Cancel opened=Yes ext=42 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=42 explicit=Yes base=1;h after Cancel;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOk')]
    procedure Transfer_VarParameter_SubscriberCallsExtProcedure_ExtCloseRaises()
    begin
        Seed();
        Log.Flag('sub:on', true);
        Log.Flag('e1:errClose', true);
        ClearLastError();
        Observer.Observe('ok', Format(TryRunWithEvent()));
        Observer.ObserveError('run');
        ObserveLogAndRows();
        Observer.Expect('ok', 'No');
        Observer.Expect('run|text', 'One or more errors occurred while closing the page.\\e1 error in Close');
        Observer.Expect('run|code', 'TestWrapped');
#if BC28PLUS
        Observer.Expect('log', 'sub OnBeforeRun;e1 set explicit 42;base open base=0;e1 open opened=No ext=42 explicit=Yes base=1;e1 aftergetcurrrecord;h ext1=[42];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=42 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=42 explicit=Yes base=1;');
#else
        Observer.Expect('log', 'sub OnBeforeRun;e1 set explicit 42;base open base=0;e1 open opened=No ext=42 explicit=Yes base=1;h ext1=[42];h base=[1];base queryclose OK;e1 queryclose OK opened=Yes ext=42 explicit=Yes base=1;base close base=1;e1 close opened=Yes ext=42 explicit=Yes base=1;');
#endif
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRunWithEvent()
    begin
        Caller.RunWithEvent();
    end;

    [TryFunction]
    local procedure TryRunWithEventByValue()
    begin
        Caller.RunWithEventByValue();
    end;

    [TryFunction]
    local procedure TryRunWithEventTwice()
    begin
        Caller.RunWithEventTwice();
    end;

    [TryFunction]
    local procedure TryRunWithEventRun()
    begin
        Caller.RunWithEventRun();
    end;

    [TryFunction]
    local procedure TryRunWithEventRunRequestPage()
    begin
        Caller.RunWithEventRunRequestPage();
    end;

    local procedure Show(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Log.Add('h ext1=[' + RP.Ext1Ctl.Value() + ']');
        Log.Add('h base=[' + RP.BaseCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure HOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HCancel(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HSetOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.Ext1Ctl.SetValue(11);
        RP.BaseCtl.SetValue(5);
        Show(RP);
        RP.OK().Invoke();
        Log.Add('h after OK');
    end;

    [RequestPageHandler]
    procedure HLeave(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        Log.Add('h leave');
    end;

    [RequestPageHandler]
    procedure HRaise(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        Show(RP);
        Log.Add('h raise');
        Error('handler raised');
    end;

    [RequestPageHandler]
    procedure HOkThenCancel(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.Cancel().Invoke();
        Log.Add('h after Cancel');
    end;

    [RequestPageHandler]
    procedure HOkThenOk(var RP: TestRequestPage "LT ERQ1 Base")
    begin
        RP.OK().Invoke();
        Log.Add('h after OK');
        RP.OK().Invoke();
        Log.Add('h after OK 2');
    end;
}
