// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-savevalues-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); report 54074 "RPT SVT Dep Base" (app XApp A, RptSvtDepBase.al)
// local object: SaveValues and the request page triggers of the report and its extension are under test.
// Probe (al-runner issues 11668 and 11699): a report has a request page with SaveValues = true. A report extension adds fields to that page, over a variable
//   and over fields of a global record, and has request page triggers: OnOpenPage, OnClosePage and the OnValidate of a field.
//   Which values do these triggers and OnPreReport see, and which values does the next opening show?
// Cells: ReportExtension_SaveValues_<App>_<OnOpenPage>_<Close>. App: Dep = the report is in another app, Own = in the app of the extension.
//   Each test runs the report three times: "seed" types and stores 11, 12 and true; "shape" is the cell; "next" shows what is stored and cancels.
//   Values are written as <variable>/<record amount>/<record flag>.
// Results: measured on 27.5, 28.5 and 29.0, the same on all three and the same for a report of another app and of the same app.
//   The stored values are in the variables of the extension before its OnOpenPage runs. Values that the caller set on the report variable win over them.
//   What OnOpenPage writes is what the page shows. OK stores the values that the page holds at the end, also those that only OnOpenPage wrote.
//   Cancel and a handler without an action store nothing, but OnClosePage still reads the typed values. OnPreReport runs after OnClosePage, and only after OK.
//   UseRequestPage(false) runs no request page trigger; OnPreReport reads the stored values.
//   A field value that OnValidate refuses goes back to the value before it, and OK is still possible.
// Not measured: SaveAs on the report variable, a handler error, more than one extension, a source table on the request page.
// See also: tests/al-language/objects/report/properties/savevalues/Y42ReportExtRequestPage.al (codeunit 92832), RXR_SaveValues_ExtField_*: OnOpenPage of an extension reads the stored values, and Cancel stores nothing.
// BC versions: 27.5, 28.5, 29.0

codeunit 80242 "RPT SVT Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        IsOpenWrites, IsRefusesFlag : Boolean;

    procedure Set(NewOpenWrites: Boolean; NewRefusesFlag: Boolean)
    begin
        IsOpenWrites := NewOpenWrites;
        IsRefusesFlag := NewRefusesFlag;
    end;

    procedure OpenWrites(): Boolean
    begin
        exit(IsOpenWrites);
    end;

    procedure RefusesFlag(): Boolean
    begin
        exit(IsRefusesFlag);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

table 80243 "RPT SVT Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Amount; Integer) { }
        field(3; Flag; Boolean) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

report 80244 "RPT SVT Own Base"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(BaseText; BaseTextVal) { ApplicationArea = All; Caption = 'Base text'; }
                }
            }
        }
    }

    var
        BaseTextVal: Text[30];
}

reportextension 80245 "RPT SVT Dep Ext" extends "RPT SVT Dep Base"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(VarIntD; VarIntVal) { ApplicationArea = All; Caption = 'Var int'; }
                field(RowAmountD; Row.Amount) { ApplicationArea = All; Caption = 'Row amount'; }
                field(RowFlagD; Row.Flag)
                {
                    ApplicationArea = All;
                    Caption = 'Row flag';

                    trigger OnValidate()
                    begin
                        Log.Add('validate ' + ValuesD());
                        if Row.Flag and Log.RefusesFlag() then
                            Error('flag refused');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('open ' + ValuesD());
            if Log.OpenWrites() then
                SetValuesD(50);
        end;

        trigger OnClosePage()
        begin
            Log.Add('close ' + ValuesD());
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ValuesD());
    end;

    var
        Row: Record "RPT SVT Row";
        Log: Codeunit "RPT SVT Log";
        VarIntVal: Integer;

    procedure SetValuesD(NewValue: Integer)
    begin
        VarIntVal := NewValue;
        Row.Amount := NewValue + 1;
        Row.Flag := true;
    end;

    local procedure ValuesD(): Text
    begin
        exit(Format(VarIntVal, 0, 9) + '/' + Format(Row.Amount, 0, 9) + '/' + Format(Row.Flag, 0, 9));
    end;
}

reportextension 80246 "RPT SVT Own Ext" extends "RPT SVT Own Base"
{
    requestpage
    {
        layout
        {
            addlast(Options)
            {
                field(VarIntO; VarIntVal) { ApplicationArea = All; Caption = 'Var int'; }
                field(RowAmountO; Row.Amount) { ApplicationArea = All; Caption = 'Row amount'; }
                field(RowFlagO; Row.Flag)
                {
                    ApplicationArea = All;
                    Caption = 'Row flag';

                    trigger OnValidate()
                    begin
                        Log.Add('validate ' + ValuesO());
                        if Row.Flag and Log.RefusesFlag() then
                            Error('flag refused');
                    end;
                }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('open ' + ValuesO());
            if Log.OpenWrites() then
                SetValuesO(50);
        end;

        trigger OnClosePage()
        begin
            Log.Add('close ' + ValuesO());
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('pre ' + ValuesO());
    end;

    var
        Row: Record "RPT SVT Row";
        Log: Codeunit "RPT SVT Log";
        VarIntVal: Integer;

    procedure SetValuesO(NewValue: Integer)
    begin
        VarIntVal := NewValue;
        Row.Amount := NewValue + 1;
        Row.Flag := true;
    end;

    local procedure ValuesO(): Text
    begin
        exit(Format(VarIntVal, 0, 9) + '/' + Format(Row.Amount, 0, 9) + '/' + Format(Row.Flag, 0, 9));
    end;
}

codeunit 80247 "RPT SVT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVT Log";
        Step: Text;
        CloseBy: Text;

    local procedure Initialize()
    begin
        Clear(Observer);
        Log.Take();
        Log.Set(false, false);
    end;

    // The report stores its values itself, so each run starts after a Commit.
    local procedure Prepare(NewStep: Text; NewCloseBy: Text; OpenWrites: Boolean)
    begin
        Step := NewStep;
        CloseBy := NewCloseBy;
        Log.Set(OpenWrites, NewCloseBy = 'RefusedOK');
        Commit();
    end;

    local procedure WalkDep(OpenWrites: Boolean; Close: Text)
    var
        SeedReport: Report "RPT SVT Dep Base";
        ShapeReport: Report "RPT SVT Dep Base";
        NextReport: Report "RPT SVT Dep Base";
    begin
        Prepare('seed', 'TypedOK', false);
        SeedReport.RunModal();
        Log.Take(); // what the seed run shows depends on the test before it
        Prepare('shape', Close, OpenWrites);
        if Close = 'CallerUntouchedOK' then
            ShapeReport.SetValuesD(70);
        if Close = 'NoRequestPage' then
            ShapeReport.UseRequestPage(false);
        ShapeReport.RunModal();
        Observer.Observe('shape log', Log.Take());
        Prepare('next', 'UntouchedCancel', false);
        NextReport.RunModal();
        Observer.Observe('next log', Log.Take());
    end;

    [RequestPageHandler]
    procedure DepHandler(var RequestPage: TestRequestPage "RPT SVT Dep Base")
    begin
        if Step <> 'seed' then
            Observer.Observe(Step + ' shown', RequestPage.BaseText.Value() + '|' + RequestPage.VarIntD.Value() + '|' + RequestPage.RowAmountD.Value() + '|' + RequestPage.RowFlagD.Value());
        if CloseBy.StartsWith('Typed') then
            if Step = 'seed' then begin
                RequestPage.BaseText.SetValue('seed');
                RequestPage.VarIntD.SetValue(11);
                RequestPage.RowAmountD.SetValue(12);
                RequestPage.RowFlagD.SetValue(true);
            end else begin
                RequestPage.BaseText.SetValue('typed');
                RequestPage.VarIntD.SetValue(21);
                RequestPage.RowAmountD.SetValue(22);
                RequestPage.RowFlagD.SetValue(false);
            end;
        if CloseBy = 'RefusedOK' then begin
            // The stored flag is true, so it goes to false first.
            RequestPage.RowFlagD.SetValue(false);
            asserterror RequestPage.RowFlagD.SetValue(true);
            Observer.ObserveError(Step + ' error');
            Observer.Observe(Step + ' shown after the error', RequestPage.RowFlagD.Value());
        end;
        case true of
            CloseBy.EndsWith('OK'):
                RequestPage.OK().Invoke();
            CloseBy.EndsWith('Cancel'):
                RequestPage.Cancel().Invoke();
        end;
    end;

    local procedure WalkOwn(OpenWrites: Boolean; Close: Text)
    var
        SeedReport: Report "RPT SVT Own Base";
        ShapeReport: Report "RPT SVT Own Base";
        NextReport: Report "RPT SVT Own Base";
    begin
        Prepare('seed', 'TypedOK', false);
        SeedReport.RunModal();
        Log.Take(); // what the seed run shows depends on the test before it
        Prepare('shape', Close, OpenWrites);
        if Close = 'CallerUntouchedOK' then
            ShapeReport.SetValuesO(70);
        if Close = 'NoRequestPage' then
            ShapeReport.UseRequestPage(false);
        ShapeReport.RunModal();
        Observer.Observe('shape log', Log.Take());
        Prepare('next', 'UntouchedCancel', false);
        NextReport.RunModal();
        Observer.Observe('next log', Log.Take());
    end;

    [RequestPageHandler]
    procedure OwnHandler(var RequestPage: TestRequestPage "RPT SVT Own Base")
    begin
        if Step <> 'seed' then
            Observer.Observe(Step + ' shown', RequestPage.BaseText.Value() + '|' + RequestPage.VarIntO.Value() + '|' + RequestPage.RowAmountO.Value() + '|' + RequestPage.RowFlagO.Value());
        if CloseBy.StartsWith('Typed') then
            if Step = 'seed' then begin
                RequestPage.BaseText.SetValue('seed');
                RequestPage.VarIntO.SetValue(11);
                RequestPage.RowAmountO.SetValue(12);
                RequestPage.RowFlagO.SetValue(true);
            end else begin
                RequestPage.BaseText.SetValue('typed');
                RequestPage.VarIntO.SetValue(21);
                RequestPage.RowAmountO.SetValue(22);
                RequestPage.RowFlagO.SetValue(false);
            end;
        if CloseBy = 'RefusedOK' then begin
            // The stored flag is true, so it goes to false first.
            RequestPage.RowFlagO.SetValue(false);
            asserterror RequestPage.RowFlagO.SetValue(true);
            Observer.ObserveError(Step + ' error');
            Observer.Observe(Step + ' shown after the error', RequestPage.RowFlagO.Value());
        end;
        case true of
            CloseBy.EndsWith('OK'):
                RequestPage.OK().Invoke();
            CloseBy.EndsWith('Cancel'):
                RequestPage.Cancel().Invoke();
        end;
    end;

    [Test]
    [HandlerFunctions('DepHandler')]
    procedure ReportExtension_SaveValues_Dep_OpenReads_TypedOK_StoresTypedValues()
    // CLAIM: an extension with triggers on a report of another app; OnOpenPage of the extension reads the stored values; the handler types values and invokes OK: OnClosePage and OnPreReport read the typed values, and the next opening shows them.
    begin
        Initialize();
        WalkDep(false, 'TypedOK');
        Observer.Expect('shape shown', 'seed|11|12|Yes');
        Observer.Expect('shape log', 'open 11/12/true;validate 21/22/false;close 21/22/false;pre 21/22/false;');
        Observer.Expect('next shown', 'typed|21|22|No');
        Observer.Expect('next log', 'open 21/22/false;close 21/22/false;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DepHandler')]
    procedure ReportExtension_SaveValues_Dep_OpenReads_TypedCancel_KeepsStoredValues()
    // CLAIM: an extension with triggers on a report of another app; OnOpenPage of the extension reads the stored values; the handler types values and invokes Cancel: OnClosePage reads the typed values, OnPreReport does not run, and the next opening shows the values stored before.
    begin
        Initialize();
        WalkDep(false, 'TypedCancel');
        Observer.Expect('shape shown', 'seed|11|12|Yes');
        Observer.Expect('shape log', 'open 11/12/true;validate 21/22/false;close 21/22/false;');
        Observer.Expect('next shown', 'seed|11|12|Yes');
        Observer.Expect('next log', 'open 11/12/true;close 11/12/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DepHandler')]
    procedure ReportExtension_SaveValues_Dep_OpenReads_TypedNoAction_KeepsStoredValues()
    // CLAIM: an extension with triggers on a report of another app; OnOpenPage of the extension reads the stored values; the handler types values and ends without an action: the same as Cancel.
    begin
        Initialize();
        WalkDep(false, 'TypedNoAction');
        Observer.Expect('shape shown', 'seed|11|12|Yes');
        Observer.Expect('shape log', 'open 11/12/true;validate 21/22/false;close 21/22/false;');
        Observer.Expect('next shown', 'seed|11|12|Yes');
        Observer.Expect('next log', 'open 11/12/true;close 11/12/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DepHandler')]
    procedure ReportExtension_SaveValues_Dep_OpenReads_UntouchedOK_KeepsStoredValues()
    // CLAIM: an extension with triggers on a report of another app; OnOpenPage of the extension reads the stored values; the handler invokes OK: every trigger reads the stored values, and the next opening shows them.
    begin
        Initialize();
        WalkDep(false, 'UntouchedOK');
        Observer.Expect('shape shown', 'seed|11|12|Yes');
        Observer.Expect('shape log', 'open 11/12/true;close 11/12/true;pre 11/12/true;');
        Observer.Expect('next shown', 'seed|11|12|Yes');
        Observer.Expect('next log', 'open 11/12/true;close 11/12/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DepHandler')]
    procedure ReportExtension_SaveValues_Dep_OpenReads_CallerUntouchedOK_StoresCallerValues()
    // CLAIM: an extension with triggers on a report of another app; the caller set values on the report variable: every trigger reads those instead of the stored values, and OK stores them.
    begin
        Initialize();
        WalkDep(false, 'CallerUntouchedOK');
        Observer.Expect('shape shown', 'seed|70|71|Yes');
        Observer.Expect('shape log', 'open 70/71/true;close 70/71/true;pre 70/71/true;');
        Observer.Expect('next shown', 'seed|70|71|Yes');
        Observer.Expect('next log', 'open 70/71/true;close 70/71/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DepHandler')]
    procedure ReportExtension_SaveValues_Dep_OpenReads_NoRequestPage_OnPreReportReadsStoredValues()
    // CLAIM: an extension with triggers on a report of another app; UseRequestPage(false): only OnPreReport runs, and it reads the stored values.
    begin
        Initialize();
        WalkDep(false, 'NoRequestPage');
        Observer.Expect('shape log', 'pre 11/12/true;');
        Observer.Expect('next shown', 'seed|11|12|Yes');
        Observer.Expect('next log', 'open 11/12/true;close 11/12/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DepHandler')]
    procedure ReportExtension_SaveValues_Dep_OpenReads_RefusedOK_StoresValueBeforeError()
    // CLAIM: an extension with triggers on a report of another app; OnOpenPage of the extension reads the stored values; OnValidate of the flag raises an error on true after the flag went to false: the flag stays false, and OK stores false.
    begin
        Initialize();
        WalkDep(false, 'RefusedOK');
        Observer.Expect('shape shown', 'seed|11|12|Yes');
        Observer.Expect('shape error|text', 'Validation error for Field: RowFlagD,  Message = ''flag refused''');
        Observer.Expect('shape error|code', 'TestValidation');
        Observer.Expect('shape shown after the error', 'No');
        Observer.Expect('shape log', 'open 11/12/true;validate 11/12/false;validate 11/12/true;close 11/12/false;pre 11/12/false;');
        Observer.Expect('next shown', 'seed|11|12|No');
        Observer.Expect('next log', 'open 11/12/false;close 11/12/false;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DepHandler')]
    procedure ReportExtension_SaveValues_Dep_OpenWrites_TypedOK_StoresTypedValues()
    // CLAIM: an extension with triggers on a report of another app; OnOpenPage of the extension reads the stored values and writes others, which the page shows; the handler types values and invokes OK: OnClosePage and OnPreReport read the typed values, and the next opening shows them.
    begin
        Initialize();
        WalkDep(true, 'TypedOK');
        Observer.Expect('shape shown', 'seed|50|51|Yes');
        Observer.Expect('shape log', 'open 11/12/true;validate 21/22/false;close 21/22/false;pre 21/22/false;');
        Observer.Expect('next shown', 'typed|21|22|No');
        Observer.Expect('next log', 'open 21/22/false;close 21/22/false;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DepHandler')]
    procedure ReportExtension_SaveValues_Dep_OpenWrites_TypedCancel_KeepsStoredValues()
    // CLAIM: an extension with triggers on a report of another app; OnOpenPage of the extension reads the stored values and writes others, which the page shows; the handler types values and invokes Cancel: OnClosePage reads the typed values, OnPreReport does not run, and the next opening shows the values stored before.
    begin
        Initialize();
        WalkDep(true, 'TypedCancel');
        Observer.Expect('shape shown', 'seed|50|51|Yes');
        Observer.Expect('shape log', 'open 11/12/true;validate 21/22/false;close 21/22/false;');
        Observer.Expect('next shown', 'seed|11|12|Yes');
        Observer.Expect('next log', 'open 11/12/true;close 11/12/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DepHandler')]
    procedure ReportExtension_SaveValues_Dep_OpenWrites_TypedNoAction_KeepsStoredValues()
    // CLAIM: an extension with triggers on a report of another app; OnOpenPage of the extension reads the stored values and writes others, which the page shows; the handler types values and ends without an action: the same as Cancel.
    begin
        Initialize();
        WalkDep(true, 'TypedNoAction');
        Observer.Expect('shape shown', 'seed|50|51|Yes');
        Observer.Expect('shape log', 'open 11/12/true;validate 21/22/false;close 21/22/false;');
        Observer.Expect('next shown', 'seed|11|12|Yes');
        Observer.Expect('next log', 'open 11/12/true;close 11/12/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DepHandler')]
    procedure ReportExtension_SaveValues_Dep_OpenWrites_UntouchedOK_StoresOnOpenPageValues()
    // CLAIM: an extension with triggers on a report of another app; OnOpenPage of the extension reads the stored values and writes others, which the page shows; the handler invokes OK: OnClosePage and OnPreReport read the values of OnOpenPage, and the next opening shows them.
    begin
        Initialize();
        WalkDep(true, 'UntouchedOK');
        Observer.Expect('shape shown', 'seed|50|51|Yes');
        Observer.Expect('shape log', 'open 11/12/true;close 50/51/true;pre 50/51/true;');
        Observer.Expect('next shown', 'seed|50|51|Yes');
        Observer.Expect('next log', 'open 50/51/true;close 50/51/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DepHandler')]
    procedure ReportExtension_SaveValues_Dep_OpenWrites_CallerUntouchedOK_StoresOnOpenPageValues()
    // CLAIM: an extension with triggers on a report of another app; the caller set values on the report variable: OnOpenPage reads those of the caller, and OK stores those of OnOpenPage.
    begin
        Initialize();
        WalkDep(true, 'CallerUntouchedOK');
        Observer.Expect('shape shown', 'seed|50|51|Yes');
        Observer.Expect('shape log', 'open 70/71/true;close 50/51/true;pre 50/51/true;');
        Observer.Expect('next shown', 'seed|50|51|Yes');
        Observer.Expect('next log', 'open 50/51/true;close 50/51/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure ReportExtension_SaveValues_Own_OpenReads_TypedOK_StoresTypedValues()
    // CLAIM: an extension with triggers on a report of the same app; OnOpenPage of the extension reads the stored values; the handler types values and invokes OK: OnClosePage and OnPreReport read the typed values, and the next opening shows them.
    begin
        Initialize();
        WalkOwn(false, 'TypedOK');
        Observer.Expect('shape shown', 'seed|11|12|Yes');
        Observer.Expect('shape log', 'open 11/12/true;validate 21/22/false;close 21/22/false;pre 21/22/false;');
        Observer.Expect('next shown', 'typed|21|22|No');
        Observer.Expect('next log', 'open 21/22/false;close 21/22/false;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure ReportExtension_SaveValues_Own_OpenReads_TypedCancel_KeepsStoredValues()
    // CLAIM: an extension with triggers on a report of the same app; OnOpenPage of the extension reads the stored values; the handler types values and invokes Cancel: OnClosePage reads the typed values, OnPreReport does not run, and the next opening shows the values stored before.
    begin
        Initialize();
        WalkOwn(false, 'TypedCancel');
        Observer.Expect('shape shown', 'seed|11|12|Yes');
        Observer.Expect('shape log', 'open 11/12/true;validate 21/22/false;close 21/22/false;');
        Observer.Expect('next shown', 'seed|11|12|Yes');
        Observer.Expect('next log', 'open 11/12/true;close 11/12/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure ReportExtension_SaveValues_Own_OpenReads_TypedNoAction_KeepsStoredValues()
    // CLAIM: an extension with triggers on a report of the same app; OnOpenPage of the extension reads the stored values; the handler types values and ends without an action: the same as Cancel.
    begin
        Initialize();
        WalkOwn(false, 'TypedNoAction');
        Observer.Expect('shape shown', 'seed|11|12|Yes');
        Observer.Expect('shape log', 'open 11/12/true;validate 21/22/false;close 21/22/false;');
        Observer.Expect('next shown', 'seed|11|12|Yes');
        Observer.Expect('next log', 'open 11/12/true;close 11/12/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure ReportExtension_SaveValues_Own_OpenReads_UntouchedOK_KeepsStoredValues()
    // CLAIM: an extension with triggers on a report of the same app; OnOpenPage of the extension reads the stored values; the handler invokes OK: every trigger reads the stored values, and the next opening shows them.
    begin
        Initialize();
        WalkOwn(false, 'UntouchedOK');
        Observer.Expect('shape shown', 'seed|11|12|Yes');
        Observer.Expect('shape log', 'open 11/12/true;close 11/12/true;pre 11/12/true;');
        Observer.Expect('next shown', 'seed|11|12|Yes');
        Observer.Expect('next log', 'open 11/12/true;close 11/12/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure ReportExtension_SaveValues_Own_OpenReads_CallerUntouchedOK_StoresCallerValues()
    // CLAIM: an extension with triggers on a report of the same app; the caller set values on the report variable: every trigger reads those instead of the stored values, and OK stores them.
    begin
        Initialize();
        WalkOwn(false, 'CallerUntouchedOK');
        Observer.Expect('shape shown', 'seed|70|71|Yes');
        Observer.Expect('shape log', 'open 70/71/true;close 70/71/true;pre 70/71/true;');
        Observer.Expect('next shown', 'seed|70|71|Yes');
        Observer.Expect('next log', 'open 70/71/true;close 70/71/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure ReportExtension_SaveValues_Own_OpenReads_NoRequestPage_OnPreReportReadsStoredValues()
    // CLAIM: an extension with triggers on a report of the same app; UseRequestPage(false): only OnPreReport runs, and it reads the stored values.
    begin
        Initialize();
        WalkOwn(false, 'NoRequestPage');
        Observer.Expect('shape log', 'pre 11/12/true;');
        Observer.Expect('next shown', 'seed|11|12|Yes');
        Observer.Expect('next log', 'open 11/12/true;close 11/12/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure ReportExtension_SaveValues_Own_OpenReads_RefusedOK_StoresValueBeforeError()
    // CLAIM: an extension with triggers on a report of the same app; OnOpenPage of the extension reads the stored values; OnValidate of the flag raises an error on true after the flag went to false: the flag stays false, and OK stores false.
    begin
        Initialize();
        WalkOwn(false, 'RefusedOK');
        Observer.Expect('shape shown', 'seed|11|12|Yes');
        Observer.Expect('shape error|text', 'Validation error for Field: RowFlagO,  Message = ''flag refused''');
        Observer.Expect('shape error|code', 'TestValidation');
        Observer.Expect('shape shown after the error', 'No');
        Observer.Expect('shape log', 'open 11/12/true;validate 11/12/false;validate 11/12/true;close 11/12/false;pre 11/12/false;');
        Observer.Expect('next shown', 'seed|11|12|No');
        Observer.Expect('next log', 'open 11/12/false;close 11/12/false;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure ReportExtension_SaveValues_Own_OpenWrites_TypedOK_StoresTypedValues()
    // CLAIM: an extension with triggers on a report of the same app; OnOpenPage of the extension reads the stored values and writes others, which the page shows; the handler types values and invokes OK: OnClosePage and OnPreReport read the typed values, and the next opening shows them.
    begin
        Initialize();
        WalkOwn(true, 'TypedOK');
        Observer.Expect('shape shown', 'seed|50|51|Yes');
        Observer.Expect('shape log', 'open 11/12/true;validate 21/22/false;close 21/22/false;pre 21/22/false;');
        Observer.Expect('next shown', 'typed|21|22|No');
        Observer.Expect('next log', 'open 21/22/false;close 21/22/false;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure ReportExtension_SaveValues_Own_OpenWrites_TypedCancel_KeepsStoredValues()
    // CLAIM: an extension with triggers on a report of the same app; OnOpenPage of the extension reads the stored values and writes others, which the page shows; the handler types values and invokes Cancel: OnClosePage reads the typed values, OnPreReport does not run, and the next opening shows the values stored before.
    begin
        Initialize();
        WalkOwn(true, 'TypedCancel');
        Observer.Expect('shape shown', 'seed|50|51|Yes');
        Observer.Expect('shape log', 'open 11/12/true;validate 21/22/false;close 21/22/false;');
        Observer.Expect('next shown', 'seed|11|12|Yes');
        Observer.Expect('next log', 'open 11/12/true;close 11/12/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure ReportExtension_SaveValues_Own_OpenWrites_TypedNoAction_KeepsStoredValues()
    // CLAIM: an extension with triggers on a report of the same app; OnOpenPage of the extension reads the stored values and writes others, which the page shows; the handler types values and ends without an action: the same as Cancel.
    begin
        Initialize();
        WalkOwn(true, 'TypedNoAction');
        Observer.Expect('shape shown', 'seed|50|51|Yes');
        Observer.Expect('shape log', 'open 11/12/true;validate 21/22/false;close 21/22/false;');
        Observer.Expect('next shown', 'seed|11|12|Yes');
        Observer.Expect('next log', 'open 11/12/true;close 11/12/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure ReportExtension_SaveValues_Own_OpenWrites_UntouchedOK_StoresOnOpenPageValues()
    // CLAIM: an extension with triggers on a report of the same app; OnOpenPage of the extension reads the stored values and writes others, which the page shows; the handler invokes OK: OnClosePage and OnPreReport read the values of OnOpenPage, and the next opening shows them.
    begin
        Initialize();
        WalkOwn(true, 'UntouchedOK');
        Observer.Expect('shape shown', 'seed|50|51|Yes');
        Observer.Expect('shape log', 'open 11/12/true;close 50/51/true;pre 50/51/true;');
        Observer.Expect('next shown', 'seed|50|51|Yes');
        Observer.Expect('next log', 'open 50/51/true;close 50/51/true;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OwnHandler')]
    procedure ReportExtension_SaveValues_Own_OpenWrites_CallerUntouchedOK_StoresOnOpenPageValues()
    // CLAIM: an extension with triggers on a report of the same app; the caller set values on the report variable: OnOpenPage reads those of the caller, and OK stores those of OnOpenPage.
    begin
        Initialize();
        WalkOwn(true, 'CallerUntouchedOK');
        Observer.Expect('shape shown', 'seed|50|51|Yes');
        Observer.Expect('shape log', 'open 70/71/true;close 50/51/true;pre 50/51/true;');
        Observer.Expect('next shown', 'seed|50|51|Yes');
        Observer.Expect('next log', 'open 50/51/true;close 50/51/true;');
        Observer.Verify();
    end;
}
