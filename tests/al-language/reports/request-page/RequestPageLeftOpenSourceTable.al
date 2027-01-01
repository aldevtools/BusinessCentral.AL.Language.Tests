// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001), LT Y Line (75530), ALT Triggered (60002) with its extension ALTTriggeredOrder.TableExt.al (60024), ALT Trigger Log (60003),
//   the subscribers ALTTableEventSubscriber.al (60016) and ALTGlobalTriggerSubscriber.al (60025); own reports 83940 to 83946
// Probe (al-runner issue 6924): a request page WITH a source table, whose handler returns without OK, Cancel or another close action. Dimensions: a
//   temporary table with one row or none, or a database table, with and without code; the handler changes nothing, a field, the primary key or a control on
//   a variable of the request page; OnQueryClosePage that answers true or false, or none; a page with row triggers; Report.Run, Report.RunModal, RunModal of
//   a report variable, RunRequestPage.
//   Each test observes the last error after the call, then the trace: the triggers of the request page and the report with the fields of Rec and the rows of
//   its table, then the stored rows and the table triggers that ran.
// Results: measured on BC 27.5, 28.5 and 29.0 (CI), the same values on all three, no version guard. BC closes a request page that the handler leaves
//   open with the action Cancel. The source table (temporary or database, on a row or not, with or without code) makes no difference.
//   OnQueryClosePage true, or none: OnClosePage runs, the report does not run, there is no error, and RunRequestPage returns an empty text.
//   OnQueryClosePage false: OnClosePage does not run. The last error is FormCloseNotAllowed, but the call itself raises no error, and the report runs with
//   the values the handler set: OnPreReport sees the changed Rec. RunRequestPage returns the parameters.
//   A change of a field or of the primary key stays in Rec: OnModifyRecord does not run and neither table is written. SetValue on a field does run the
//   OnValidate triggers of a table with code.
// Measured elsewhere: the same without a source table (Y42RequestLeftOpen.al); a changed row at OK and Cancel (open PRs 2814, 2859 and 2863).
// Not measured: parts on the request page, a request page of a report extension, SaveValues with a source table.
// BC versions: 27.5, 28.5, 29.0

// local object: the request page, its source table and its triggers are what is measured
// temporary table, one row with a blank key inserted in OnOpenPage
report 83940 "RPT RLO TempRow"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT Y Line";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(KeyCtl; Rec.DocNo) { ApplicationArea = All; }
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.Insert();
            Log.Add('OnOpenPage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(Log.Answer('may close'));
        end;

        trigger OnClosePage()
        begin
            Log.Add('OnClosePage ' + Shown());
        end;
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('OnPreReport ' + Shown());
    end;

    trigger OnPostReport()
    begin
        Log.Add('OnPostReport');
    end;

    // The fields of Rec, then the rows of its table, read through a second variable.
    local procedure Shown(): Text
    var
        Row: Record "LT Y Line" temporary;
        Rows: Text;
    begin
        Row.Copy(Rec, true);
        Row.Reset();
        if Row.FindSet() then
            repeat
                Rows += '[' + Format(Row.DocNo) + '|' + Row.Descr + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec.DocNo) + '|' + Rec.Descr + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// temporary table, one row, and a control on a variable of the request page
report 83941 "RPT RLO TempVariable"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT Y Line";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(KeyCtl; Rec.DocNo) { ApplicationArea = All; }
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
                field(ChoiceCtl; Choice) { ApplicationArea = All; }
            }
        }

        var
            Choice: Text;

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.Insert();
            Choice := 'open';
            Log.Add('OnOpenPage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown() + ' choice=' + Choice);
            exit(Log.Answer('may close'));
        end;

        trigger OnClosePage()
        begin
            Log.Add('OnClosePage ' + Shown() + ' choice=' + Choice);
        end;
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('OnPreReport ' + Shown());
    end;

    trigger OnPostReport()
    begin
        Log.Add('OnPostReport');
    end;

    // The fields of Rec, then the rows of its table, read through a second variable.
    local procedure Shown(): Text
    var
        Row: Record "LT Y Line" temporary;
        Rows: Text;
    begin
        Row.Copy(Rec, true);
        Row.Reset();
        if Row.FindSet() then
            repeat
                Rows += '[' + Format(Row.DocNo) + '|' + Row.Descr + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec.DocNo) + '|' + Rec.Descr + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// temporary table, one row, a page with OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord
report 83942 "RPT RLO TempRowTriggers"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT Y Line";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(KeyCtl; Rec.DocNo) { ApplicationArea = All; }
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.Insert();
            Log.Add('OnOpenPage');
        end;

        trigger OnAfterGetRecord()
        begin
            Log.Add('OnAfterGetRecord ' + Shown());
        end;

        trigger OnAfterGetCurrRecord()
        begin
            Log.Add('OnAfterGetCurrRecord ' + Shown());
        end;

        trigger OnModifyRecord(): Boolean
        begin
            Log.Add('OnModifyRecord x=[' + Format(xRec.DocNo) + '] ' + Shown());
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(Log.Answer('may close'));
        end;

        trigger OnClosePage()
        begin
            Log.Add('OnClosePage ' + Shown());
        end;
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('OnPreReport ' + Shown());
    end;

    trigger OnPostReport()
    begin
        Log.Add('OnPostReport');
    end;

    // The fields of Rec, then the rows of its table, read through a second variable.
    local procedure Shown(): Text
    var
        Row: Record "LT Y Line" temporary;
        Rows: Text;
    begin
        Row.Copy(Rec, true);
        Row.Reset();
        if Row.FindSet() then
            repeat
                Rows += '[' + Format(Row.DocNo) + '|' + Row.Descr + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec.DocNo) + '|' + Rec.Descr + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// temporary table without a row
report 83943 "RPT RLO TempNoRow"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT Y Line";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(KeyCtl; Rec.DocNo) { ApplicationArea = All; }
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Log.Add('OnOpenPage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(Log.Answer('may close'));
        end;

        trigger OnClosePage()
        begin
            Log.Add('OnClosePage ' + Shown());
        end;
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('OnPreReport ' + Shown());
    end;

    trigger OnPostReport()
    begin
        Log.Add('OnPostReport');
    end;

    // The fields of Rec, then the rows of its table, read through a second variable.
    local procedure Shown(): Text
    var
        Row: Record "LT Y Line" temporary;
        Rows: Text;
    begin
        Row.Copy(Rec, true);
        Row.Reset();
        if Row.FindSet() then
            repeat
                Rows += '[' + Format(Row.DocNo) + '|' + Row.Descr + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec.DocNo) + '|' + Rec.Descr + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// temporary table, one row, a page without OnQueryClosePage
report 83944 "RPT RLO TempNoQueryClose"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT Y Line";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(KeyCtl; Rec.DocNo) { ApplicationArea = All; }
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.Insert();
            Log.Add('OnOpenPage');
        end;

        trigger OnClosePage()
        begin
            Log.Add('OnClosePage ' + Shown());
        end;
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('OnPreReport ' + Shown());
    end;

    trigger OnPostReport()
    begin
        Log.Add('OnPostReport');
    end;

    // The fields of Rec, then the rows of its table, read through a second variable.
    local procedure Shown(): Text
    var
        Row: Record "LT Y Line" temporary;
        Rows: Text;
    begin
        Row.Copy(Rec, true);
        Row.Reset();
        if Row.FindSet() then
            repeat
                Rows += '[' + Format(Row.DocNo) + '|' + Row.Descr + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec.DocNo) + '|' + Rec.Descr + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// database table without code, on its only row
report 83945 "RPT RLO DbRow"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT Y Line";

        layout
        {
            area(Content)
            {
                field(KeyCtl; Rec.DocNo) { ApplicationArea = All; }
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.FindFirst();
            Log.Add('OnOpenPage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(Log.Answer('may close'));
        end;

        trigger OnClosePage()
        begin
            Log.Add('OnClosePage ' + Shown());
        end;
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('OnPreReport ' + Shown());
    end;

    trigger OnPostReport()
    begin
        Log.Add('OnPostReport');
    end;

    // The fields of Rec, then the rows of its table, read through a second variable.
    local procedure Shown(): Text
    var
        Row: Record "LT Y Line";
        Rows: Text;
    begin
        if Row.FindSet() then
            repeat
                Rows += '[' + Format(Row.DocNo) + '|' + Row.Descr + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec.DocNo) + '|' + Rec.Descr + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// database table with triggers that write to a log table
report 83946 "RPT RLO DbTableCode"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "ALT Triggered";

        layout
        {
            area(Content)
            {
                field(KeyCtl; Rec."Entry No.") { ApplicationArea = All; }
                field(TextCtl; Rec."Watched Field") { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.FindFirst();
            Log.Add('OnOpenPage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(Log.Answer('may close'));
        end;

        trigger OnClosePage()
        begin
            Log.Add('OnClosePage ' + Shown());
        end;
    }

    var
        Log: Codeunit "SH Trace";

    trigger OnPreReport()
    begin
        Log.Add('OnPreReport ' + Shown());
    end;

    trigger OnPostReport()
    begin
        Log.Add('OnPostReport');
    end;

    // The fields of Rec, then the rows of its table, read through a second variable.
    local procedure Shown(): Text
    var
        Row: Record "ALT Triggered";
        Rows: Text;
    begin
        if Row.FindSet() then
            repeat
                Rows += '[' + Format(Row."Entry No.") + '|' + Row."Watched Field" + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec."Entry No.") + '|' + Rec."Watched Field" + '] rows=' + Rows);
    end;
}

codeunit 83947 "RPT RLO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Change: Text;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseTrue_NoChange_Run_ReportNotRun()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers true; the handler only reads the controls and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'NoChange';
        Report.Run(Report::"RPT RLO TempRow");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [|];OnQueryClosePage Cancel rec=[|] rows=[|];OnClosePage rec=[|] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseTrue_Field_Run_ReportNotRun()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers true; the handler sets a field and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'Field';
        Report.Run(Report::"RPT RLO TempRow");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [|];set [|typed];OnQueryClosePage Cancel rec=[|typed] rows=[|];OnClosePage rec=[|typed] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseTrue_Key_Run_ReportNotRun()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers true; the handler sets the primary key and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'Key';
        Report.Run(Report::"RPT RLO TempRow");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [|];set [N|];OnQueryClosePage Cancel rec=[N|] rows=[|];OnClosePage rec=[N|] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseFalse_NoChange_Run_CloseNotAllowedReportRuns()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers false; the handler only reads the controls and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'NoChange';
        Report.Run(Report::"RPT RLO TempRow");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [|];OnQueryClosePage Cancel rec=[|] rows=[|];OnPreReport rec=[|] rows=[|];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseFalse_Field_Run_CloseNotAllowedReportRuns()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers false; the handler sets a field and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'Field';
        Report.Run(Report::"RPT RLO TempRow");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [|];set [|typed];OnQueryClosePage Cancel rec=[|typed] rows=[|];OnPreReport rec=[|typed] rows=[|];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseFalse_Key_Run_CloseNotAllowedReportRuns()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers false; the handler sets the primary key and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'Key';
        Report.Run(Report::"RPT RLO TempRow");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [|];set [N|];OnQueryClosePage Cancel rec=[N|] rows=[|];OnPreReport rec=[N|] rows=[|];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowTriggersHandler')]
    procedure RequestPageLeftOpen_TempRowTriggers_QueryCloseTrue_NoChange_Run_ReportNotRun()
    // CLAIM: temporary table, one row, a page with OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord, OnQueryClosePage answers true; the handler only reads the controls and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'NoChange';
        Report.Run(Report::"RPT RLO TempRowTriggers");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;OnAfterGetRecord rec=[|] rows=[|];OnAfterGetCurrRecord rec=[|] rows=[|];opened [|];OnQueryClosePage Cancel rec=[|] rows=[|];OnClosePage rec=[|] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowTriggersHandler')]
    procedure RequestPageLeftOpen_TempRowTriggers_QueryCloseTrue_Field_Run_ReportNotRun()
    // CLAIM: temporary table, one row, a page with OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord, OnQueryClosePage answers true; the handler sets a field and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'Field';
        Report.Run(Report::"RPT RLO TempRowTriggers");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;OnAfterGetRecord rec=[|] rows=[|];OnAfterGetCurrRecord rec=[|] rows=[|];opened [|];set [|typed];OnQueryClosePage Cancel rec=[|typed] rows=[|];OnClosePage rec=[|typed] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowTriggersHandler')]
    procedure RequestPageLeftOpen_TempRowTriggers_QueryCloseTrue_Key_Run_ReportNotRun()
    // CLAIM: temporary table, one row, a page with OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord, OnQueryClosePage answers true; the handler sets the primary key and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'Key';
        Report.Run(Report::"RPT RLO TempRowTriggers");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;OnAfterGetRecord rec=[|] rows=[|];OnAfterGetCurrRecord rec=[|] rows=[|];opened [|];set [N|];OnQueryClosePage Cancel rec=[N|] rows=[|];OnClosePage rec=[N|] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowTriggersHandler')]
    procedure RequestPageLeftOpen_TempRowTriggers_QueryCloseFalse_NoChange_Run_CloseNotAllowedReportRuns()
    // CLAIM: temporary table, one row, a page with OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord, OnQueryClosePage answers false; the handler only reads the controls and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'NoChange';
        Report.Run(Report::"RPT RLO TempRowTriggers");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;OnAfterGetRecord rec=[|] rows=[|];OnAfterGetCurrRecord rec=[|] rows=[|];opened [|];OnQueryClosePage Cancel rec=[|] rows=[|];OnPreReport rec=[|] rows=[|];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowTriggersHandler')]
    procedure RequestPageLeftOpen_TempRowTriggers_QueryCloseFalse_Field_Run_CloseNotAllowedReportRuns()
    // CLAIM: temporary table, one row, a page with OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord, OnQueryClosePage answers false; the handler sets a field and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'Field';
        Report.Run(Report::"RPT RLO TempRowTriggers");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;OnAfterGetRecord rec=[|] rows=[|];OnAfterGetCurrRecord rec=[|] rows=[|];opened [|];set [|typed];OnQueryClosePage Cancel rec=[|typed] rows=[|];OnPreReport rec=[|typed] rows=[|];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowTriggersHandler')]
    procedure RequestPageLeftOpen_TempRowTriggers_QueryCloseFalse_Key_Run_CloseNotAllowedReportRuns()
    // CLAIM: temporary table, one row, a page with OnAfterGetRecord, OnAfterGetCurrRecord and OnModifyRecord, OnQueryClosePage answers false; the handler sets the primary key and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'Key';
        Report.Run(Report::"RPT RLO TempRowTriggers");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;OnAfterGetRecord rec=[|] rows=[|];OnAfterGetCurrRecord rec=[|] rows=[|];opened [|];set [N|];OnQueryClosePage Cancel rec=[N|] rows=[|];OnPreReport rec=[N|] rows=[|];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbRowHandler')]
    procedure RequestPageLeftOpen_DbRow_QueryCloseTrue_NoChange_Run_ReportNotRun()
    // CLAIM: database table without code, on its only row, OnQueryClosePage answers true; the handler only reads the controls and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'NoChange';
        Report.Run(Report::"RPT RLO DbRow");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [A|stored];OnQueryClosePage Cancel rec=[A|stored] rows=[A|stored];OnClosePage rec=[A|stored] rows=[A|stored]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbRowHandler')]
    procedure RequestPageLeftOpen_DbRow_QueryCloseTrue_Field_Run_ReportNotRun()
    // CLAIM: database table without code, on its only row, OnQueryClosePage answers true; the handler sets a field and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'Field';
        Report.Run(Report::"RPT RLO DbRow");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [A|stored];set [A|typed];OnQueryClosePage Cancel rec=[A|typed] rows=[A|stored];OnClosePage rec=[A|typed] rows=[A|stored]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbRowHandler')]
    procedure RequestPageLeftOpen_DbRow_QueryCloseTrue_Key_Run_ReportNotRun()
    // CLAIM: database table without code, on its only row, OnQueryClosePage answers true; the handler sets the primary key and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'Key';
        Report.Run(Report::"RPT RLO DbRow");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [A|stored];set [N|stored];OnQueryClosePage Cancel rec=[N|stored] rows=[A|stored];OnClosePage rec=[N|stored] rows=[A|stored]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbRowHandler')]
    procedure RequestPageLeftOpen_DbRow_QueryCloseFalse_NoChange_Run_CloseNotAllowedReportRuns()
    // CLAIM: database table without code, on its only row, OnQueryClosePage answers false; the handler only reads the controls and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'NoChange';
        Report.Run(Report::"RPT RLO DbRow");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [A|stored];OnQueryClosePage Cancel rec=[A|stored] rows=[A|stored];OnPreReport rec=[A|stored] rows=[A|stored];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbRowHandler')]
    procedure RequestPageLeftOpen_DbRow_QueryCloseFalse_Field_Run_CloseNotAllowedReportRuns()
    // CLAIM: database table without code, on its only row, OnQueryClosePage answers false; the handler sets a field and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'Field';
        Report.Run(Report::"RPT RLO DbRow");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [A|stored];set [A|typed];OnQueryClosePage Cancel rec=[A|typed] rows=[A|stored];OnPreReport rec=[A|typed] rows=[A|stored];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbRowHandler')]
    procedure RequestPageLeftOpen_DbRow_QueryCloseFalse_Key_Run_CloseNotAllowedReportRuns()
    // CLAIM: database table without code, on its only row, OnQueryClosePage answers false; the handler sets the primary key and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'Key';
        Report.Run(Report::"RPT RLO DbRow");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [A|stored];set [N|stored];OnQueryClosePage Cancel rec=[N|stored] rows=[A|stored];OnPreReport rec=[N|stored] rows=[A|stored];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageLeftOpen_DbTableCode_QueryCloseTrue_NoChange_Run_ReportNotRun()
    // CLAIM: database table with triggers that write to a log table, OnQueryClosePage answers true; the handler only reads the controls and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'NoChange';
        Report.Run(Report::"RPT RLO DbTableCode");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [1|stored];OnQueryClosePage Cancel rec=[1|stored] rows=[1|stored];OnClosePage rec=[1|stored] rows=[1|stored]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageLeftOpen_DbTableCode_QueryCloseTrue_Field_Run_ReportNotRun()
    // CLAIM: database table with triggers that write to a log table, OnQueryClosePage answers true; the handler sets a field and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, the OnValidate triggers run and write their log, the row in the source table does not change.
    begin
        Initialize(true);
        Change := 'Field';
        Report.Run(Report::"RPT RLO DbTableCode");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [1|stored];set [1|typed];OnQueryClosePage Cancel rec=[1|typed] rows=[1|stored];OnClosePage rec=[1|typed] rows=[1|stored]; stored[A|stored][1|stored] triggers TABLEONBEFOREVALIDATE TABLEEXTONBEFOREVALIDATE ONVALIDATE TABLEEXTONAFTERVALIDATE TABLEONAFTERVALIDATE');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageLeftOpen_DbTableCode_QueryCloseTrue_Key_Run_ReportNotRun()
    // CLAIM: database table with triggers that write to a log table, OnQueryClosePage answers true; the handler sets the primary key and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'Key';
        Report.Run(Report::"RPT RLO DbTableCode");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [1|stored];set [9|stored];OnQueryClosePage Cancel rec=[9|stored] rows=[1|stored];OnClosePage rec=[9|stored] rows=[1|stored]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageLeftOpen_DbTableCode_QueryCloseFalse_NoChange_Run_CloseNotAllowedReportRuns()
    // CLAIM: database table with triggers that write to a log table, OnQueryClosePage answers false; the handler only reads the controls and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'NoChange';
        Report.Run(Report::"RPT RLO DbTableCode");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [1|stored];OnQueryClosePage Cancel rec=[1|stored] rows=[1|stored];OnPreReport rec=[1|stored] rows=[1|stored];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageLeftOpen_DbTableCode_QueryCloseFalse_Field_Run_CloseNotAllowedReportRuns()
    // CLAIM: database table with triggers that write to a log table, OnQueryClosePage answers false; the handler sets a field and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, the OnValidate triggers run and write their log, the row in the source table does not change.
    begin
        Initialize(false);
        Change := 'Field';
        Report.Run(Report::"RPT RLO DbTableCode");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [1|stored];set [1|typed];OnQueryClosePage Cancel rec=[1|typed] rows=[1|stored];OnPreReport rec=[1|typed] rows=[1|stored];OnPostReport; stored[A|stored][1|stored] triggers TABLEONBEFOREVALIDATE TABLEEXTONBEFOREVALIDATE ONVALIDATE TABLEEXTONAFTERVALIDATE TABLEONAFTERVALIDATE');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageLeftOpen_DbTableCode_QueryCloseFalse_Key_Run_CloseNotAllowedReportRuns()
    // CLAIM: database table with triggers that write to a log table, OnQueryClosePage answers false; the handler sets the primary key and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'Key';
        Report.Run(Report::"RPT RLO DbTableCode");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [1|stored];set [9|stored];OnQueryClosePage Cancel rec=[9|stored] rows=[1|stored];OnPreReport rec=[9|stored] rows=[1|stored];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempVariableHandler')]
    procedure RequestPageLeftOpen_TempVariable_QueryCloseTrue_NoChange_Run_ReportNotRun()
    // CLAIM: temporary table, one row, and a control on a variable of the request page, OnQueryClosePage answers true; the handler only reads the controls and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'NoChange';
        Report.Run(Report::"RPT RLO TempVariable");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [||open];OnQueryClosePage Cancel rec=[|] rows=[|] choice=open;OnClosePage rec=[|] rows=[|] choice=open; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempVariableHandler')]
    procedure RequestPageLeftOpen_TempVariable_QueryCloseTrue_Variable_Run_ReportNotRun()
    // CLAIM: temporary table, one row, and a control on a variable of the request page, OnQueryClosePage answers true; the handler sets the control on the variable and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'Variable';
        Report.Run(Report::"RPT RLO TempVariable");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [||open];set [||typed];OnQueryClosePage Cancel rec=[|] rows=[|] choice=typed;OnClosePage rec=[|] rows=[|] choice=typed; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempVariableHandler')]
    procedure RequestPageLeftOpen_TempVariable_QueryCloseTrue_Field_Run_ReportNotRun()
    // CLAIM: temporary table, one row, and a control on a variable of the request page, OnQueryClosePage answers true; the handler sets a field and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'Field';
        Report.Run(Report::"RPT RLO TempVariable");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [||open];set [|typed|open];OnQueryClosePage Cancel rec=[|typed] rows=[|] choice=open;OnClosePage rec=[|typed] rows=[|] choice=open; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempVariableHandler')]
    procedure RequestPageLeftOpen_TempVariable_QueryCloseFalse_NoChange_Run_CloseNotAllowedReportRuns()
    // CLAIM: temporary table, one row, and a control on a variable of the request page, OnQueryClosePage answers false; the handler only reads the controls and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'NoChange';
        Report.Run(Report::"RPT RLO TempVariable");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [||open];OnQueryClosePage Cancel rec=[|] rows=[|] choice=open;OnPreReport rec=[|] rows=[|];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempVariableHandler')]
    procedure RequestPageLeftOpen_TempVariable_QueryCloseFalse_Variable_Run_CloseNotAllowedReportRuns()
    // CLAIM: temporary table, one row, and a control on a variable of the request page, OnQueryClosePage answers false; the handler sets the control on the variable and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'Variable';
        Report.Run(Report::"RPT RLO TempVariable");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [||open];set [||typed];OnQueryClosePage Cancel rec=[|] rows=[|] choice=typed;OnPreReport rec=[|] rows=[|];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempVariableHandler')]
    procedure RequestPageLeftOpen_TempVariable_QueryCloseFalse_Field_Run_CloseNotAllowedReportRuns()
    // CLAIM: temporary table, one row, and a control on a variable of the request page, OnQueryClosePage answers false; the handler sets a field and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'Field';
        Report.Run(Report::"RPT RLO TempVariable");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [||open];set [|typed|open];OnQueryClosePage Cancel rec=[|typed] rows=[|] choice=open;OnPreReport rec=[|typed] rows=[|];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempNoRowHandler')]
    procedure RequestPageLeftOpen_TempNoRow_QueryCloseTrue_NoChange_Run_ReportNotRun()
    // CLAIM: temporary table without a row, OnQueryClosePage answers true; the handler only reads the controls and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'NoChange';
        Report.Run(Report::"RPT RLO TempNoRow");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [|];OnQueryClosePage Cancel rec=[|] rows=;OnClosePage rec=[|] rows=; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempNoRowHandler')]
    procedure RequestPageLeftOpen_TempNoRow_QueryCloseFalse_NoChange_Run_CloseNotAllowedReportRuns()
    // CLAIM: temporary table without a row, OnQueryClosePage answers false; the handler only reads the controls and returns without OK or Cancel; Report.Run: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'NoChange';
        Report.Run(Report::"RPT RLO TempNoRow");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [|];OnQueryClosePage Cancel rec=[|] rows=;OnPreReport rec=[|] rows=;OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempNoQueryCloseHandler')]
    procedure RequestPageLeftOpen_TempNoQueryClose_NoChange_Run_ReportNotRun()
    // CLAIM: temporary table, one row, a page without OnQueryClosePage; the handler only reads the controls and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'NoChange';
        Report.Run(Report::"RPT RLO TempNoQueryClose");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [|];OnClosePage rec=[|] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempNoQueryCloseHandler')]
    procedure RequestPageLeftOpen_TempNoQueryClose_Field_Run_ReportNotRun()
    // CLAIM: temporary table, one row, a page without OnQueryClosePage; the handler sets a field and returns without OK or Cancel; Report.Run: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'Field';
        Report.Run(Report::"RPT RLO TempNoQueryClose");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [|];set [|typed];OnClosePage rec=[|typed] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseTrue_NoChange_RunModal_ReportNotRun()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers true; the handler only reads the controls and returns without OK or Cancel; Report.RunModal: the page closes as with Cancel, the report does not run, nothing is stored.
    begin
        Initialize(true);
        Change := 'NoChange';
        Report.RunModal(Report::"RPT RLO TempRow");
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [|];OnQueryClosePage Cancel rec=[|] rows=[|];OnClosePage rec=[|] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseFalse_NoChange_RunModal_CloseNotAllowedReportRuns()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers false; the handler only reads the controls and returns without OK or Cancel; Report.RunModal: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    begin
        Initialize(false);
        Change := 'NoChange';
        Report.RunModal(Report::"RPT RLO TempRow");
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [|];OnQueryClosePage Cancel rec=[|] rows=[|];OnPreReport rec=[|] rows=[|];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseTrue_NoChange_VarRunModal_ReportNotRun()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers true; the handler only reads the controls and returns without OK or Cancel; RunModal of a report variable: the page closes as with Cancel, the report does not run, nothing is stored.
    var
        LeftOpen: Report "RPT RLO TempRow";
    begin
        Initialize(true);
        Change := 'NoChange';
        LeftOpen.RunModal();
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [|];OnQueryClosePage Cancel rec=[|] rows=[|];OnClosePage rec=[|] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseTrue_Field_VarRunModal_ReportNotRun()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers true; the handler sets a field and returns without OK or Cancel; RunModal of a report variable: the page closes as with Cancel, the report does not run, nothing is stored.
    var
        LeftOpen: Report "RPT RLO TempRow";
    begin
        Initialize(true);
        Change := 'Field';
        LeftOpen.RunModal();
        ObserveResult();
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [|];set [|typed];OnQueryClosePage Cancel rec=[|typed] rows=[|];OnClosePage rec=[|typed] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseFalse_NoChange_VarRunModal_CloseNotAllowedReportRuns()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers false; the handler only reads the controls and returns without OK or Cancel; RunModal of a report variable: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    var
        LeftOpen: Report "RPT RLO TempRow";
    begin
        Initialize(false);
        Change := 'NoChange';
        LeftOpen.RunModal();
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [|];OnQueryClosePage Cancel rec=[|] rows=[|];OnPreReport rec=[|] rows=[|];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseFalse_Field_VarRunModal_CloseNotAllowedReportRuns()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers false; the handler sets a field and returns without OK or Cancel; RunModal of a report variable: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs, nothing is stored.
    var
        LeftOpen: Report "RPT RLO TempRow";
    begin
        Initialize(false);
        Change := 'Field';
        LeftOpen.RunModal();
        ObserveResult();
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [|];set [|typed];OnQueryClosePage Cancel rec=[|typed] rows=[|];OnPreReport rec=[|typed] rows=[|];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseTrue_NoChange_RunRequestPage_ReportNotRun()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers true; the handler only reads the controls and returns without OK or Cancel; Report.RunRequestPage: the page closes as with Cancel, the report does not run and the parameters are empty, nothing is stored.
    begin
        Initialize(true);
        Change := 'NoChange';
        Observer.Observe('parameters', Report.RunRequestPage(Report::"RPT RLO TempRow"));
        ObserveResult();
        Observer.Expect('parameters', '');
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [|];OnQueryClosePage Cancel rec=[|] rows=[|];OnClosePage rec=[|] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseTrue_Field_RunRequestPage_ReportNotRun()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers true; the handler sets a field and returns without OK or Cancel; Report.RunRequestPage: the page closes as with Cancel, the report does not run and the parameters are empty, nothing is stored.
    begin
        Initialize(true);
        Change := 'Field';
        Observer.Observe('parameters', Report.RunRequestPage(Report::"RPT RLO TempRow"));
        ObserveResult();
        Observer.Expect('parameters', '');
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [|];set [|typed];OnQueryClosePage Cancel rec=[|typed] rows=[|];OnClosePage rec=[|typed] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseFalse_NoChange_RunRequestPage_CloseNotAllowedReportRuns()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers false; the handler only reads the controls and returns without OK or Cancel; Report.RunRequestPage: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs and the parameters are returned, nothing is stored.
    begin
        Initialize(false);
        Change := 'NoChange';
        Observer.Observe('parameters', Report.RunRequestPage(Report::"RPT RLO TempRow"));
        ObserveResult();
        Observer.Expect('parameters', '<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT RLO TempRow" id="83940" />');
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [|];OnQueryClosePage Cancel rec=[|] rows=[|];OnPreReport rec=[|] rows=[|];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempRowHandler')]
    procedure RequestPageLeftOpen_TempRow_QueryCloseFalse_Field_RunRequestPage_CloseNotAllowedReportRuns()
    // CLAIM: temporary table, one row with a blank key inserted in OnOpenPage, OnQueryClosePage answers false; the handler sets a field and returns without OK or Cancel; Report.RunRequestPage: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs and the parameters are returned, nothing is stored.
    begin
        Initialize(false);
        Change := 'Field';
        Observer.Observe('parameters', Report.RunRequestPage(Report::"RPT RLO TempRow"));
        ObserveResult();
        Observer.Expect('parameters', '<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT RLO TempRow" id="83940" />');
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [|];set [|typed];OnQueryClosePage Cancel rec=[|typed] rows=[|];OnPreReport rec=[|typed] rows=[|];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbRowHandler')]
    procedure RequestPageLeftOpen_DbRow_QueryCloseTrue_NoChange_RunRequestPage_ReportNotRun()
    // CLAIM: database table without code, on its only row, OnQueryClosePage answers true; the handler only reads the controls and returns without OK or Cancel; Report.RunRequestPage: the page closes as with Cancel, the report does not run and the parameters are empty, nothing is stored.
    begin
        Initialize(true);
        Change := 'NoChange';
        Observer.Observe('parameters', Report.RunRequestPage(Report::"RPT RLO DbRow"));
        ObserveResult();
        Observer.Expect('parameters', '');
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [A|stored];OnQueryClosePage Cancel rec=[A|stored] rows=[A|stored];OnClosePage rec=[A|stored] rows=[A|stored]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbRowHandler')]
    procedure RequestPageLeftOpen_DbRow_QueryCloseTrue_Field_RunRequestPage_ReportNotRun()
    // CLAIM: database table without code, on its only row, OnQueryClosePage answers true; the handler sets a field and returns without OK or Cancel; Report.RunRequestPage: the page closes as with Cancel, the report does not run and the parameters are empty, nothing is stored.
    begin
        Initialize(true);
        Change := 'Field';
        Observer.Observe('parameters', Report.RunRequestPage(Report::"RPT RLO DbRow"));
        ObserveResult();
        Observer.Expect('parameters', '');
        Observer.Expect('error', '|');
        Observer.Expect('result', 'OnOpenPage;opened [A|stored];set [A|typed];OnQueryClosePage Cancel rec=[A|typed] rows=[A|stored];OnClosePage rec=[A|typed] rows=[A|stored]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbRowHandler')]
    procedure RequestPageLeftOpen_DbRow_QueryCloseFalse_NoChange_RunRequestPage_CloseNotAllowedReportRuns()
    // CLAIM: database table without code, on its only row, OnQueryClosePage answers false; the handler only reads the controls and returns without OK or Cancel; Report.RunRequestPage: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs and the parameters are returned, nothing is stored.
    begin
        Initialize(false);
        Change := 'NoChange';
        Observer.Observe('parameters', Report.RunRequestPage(Report::"RPT RLO DbRow"));
        ObserveResult();
        Observer.Expect('parameters', '<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT RLO DbRow" id="83945" />');
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [A|stored];OnQueryClosePage Cancel rec=[A|stored] rows=[A|stored];OnPreReport rec=[A|stored] rows=[A|stored];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbRowHandler')]
    procedure RequestPageLeftOpen_DbRow_QueryCloseFalse_Field_RunRequestPage_CloseNotAllowedReportRuns()
    // CLAIM: database table without code, on its only row, OnQueryClosePage answers false; the handler sets a field and returns without OK or Cancel; Report.RunRequestPage: no error reaches the caller, the last error is FormCloseNotAllowed, the report runs and the parameters are returned, nothing is stored.
    begin
        Initialize(false);
        Change := 'Field';
        Observer.Observe('parameters', Report.RunRequestPage(Report::"RPT RLO DbRow"));
        ObserveResult();
        Observer.Expect('parameters', '<?xml version="1.0" standalone="yes"?><ReportParameters name="RPT RLO DbRow" id="83945" />');
        Observer.Expect('error', 'FormCloseNotAllowed|The page cannot be closed at this time.');
        Observer.Expect('result', 'OnOpenPage;opened [A|stored];set [A|typed];OnQueryClosePage Cancel rec=[A|typed] rows=[A|stored];OnPreReport rec=[A|typed] rows=[A|stored];OnPostReport; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure TempRowHandler(var RequestPage: TestRequestPage "RPT RLO TempRow")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        case Change of
            'Field':
                RequestPage.TextCtl.SetValue('typed');
            'Key':
                RequestPage.KeyCtl.SetValue('N');
        end;
        if Change <> 'NoChange' then
            Log.Add('set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure TempVariableHandler(var RequestPage: TestRequestPage "RPT RLO TempVariable")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + '|' + RequestPage.ChoiceCtl.Value() + ']');
        case Change of
            'Field':
                RequestPage.TextCtl.SetValue('typed');
            'Variable':
                RequestPage.ChoiceCtl.SetValue('typed');
        end;
        if Change <> 'NoChange' then
            Log.Add('set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + '|' + RequestPage.ChoiceCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure TempRowTriggersHandler(var RequestPage: TestRequestPage "RPT RLO TempRowTriggers")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        case Change of
            'Field':
                RequestPage.TextCtl.SetValue('typed');
            'Key':
                RequestPage.KeyCtl.SetValue('N');
        end;
        if Change <> 'NoChange' then
            Log.Add('set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure TempNoRowHandler(var RequestPage: TestRequestPage "RPT RLO TempNoRow")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure TempNoQueryCloseHandler(var RequestPage: TestRequestPage "RPT RLO TempNoQueryClose")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        case Change of
            'Field':
                RequestPage.TextCtl.SetValue('typed');
        end;
        if Change <> 'NoChange' then
            Log.Add('set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure DbRowHandler(var RequestPage: TestRequestPage "RPT RLO DbRow")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        case Change of
            'Field':
                RequestPage.TextCtl.SetValue('typed');
            'Key':
                RequestPage.KeyCtl.SetValue('N');
        end;
        if Change <> 'NoChange' then
            Log.Add('set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
    end;

    [RequestPageHandler]
    procedure DbTableCodeHandler(var RequestPage: TestRequestPage "RPT RLO DbTableCode")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        case Change of
            'Field':
                RequestPage.TextCtl.SetValue('typed');
            'Key':
                RequestPage.KeyCtl.SetValue(9);
        end;
        if Change <> 'NoChange' then
            Log.Add('set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
    end;

    local procedure Initialize(MayClose: Boolean)
    var
        Line: Record "LT Y Line";
        Triggered: Record "ALT Triggered";
        TriggerLog: Record "ALT Trigger Log";
    begin
        Clear(Observer);
        Log.Reset();
        Log.SetAnswer('may close', MayClose);
        Line.DeleteAll();
        Triggered.DeleteAll();
        Line.DocNo := 'A';
        Line.Descr := 'stored';
        Line.Insert();
        Triggered."Entry No." := 1;
        Triggered."Watched Field" := 'stored';
        Triggered.Insert();
        TriggerLog.DeleteAll();
        Commit();
        ClearLastError();
    end;

    // The last error of the call, then the trace, the stored rows and the triggers of the table that ran.
    local procedure ObserveResult()
    var
        Line: Record "LT Y Line";
        Triggered: Record "ALT Triggered";
        TriggerLog: Record "ALT Trigger Log";
        Rows: Text;
    begin
        Observer.Observe('error', GetLastErrorCode() + '|' + GetLastErrorText());
        Rows := 'stored';
        if Line.FindSet() then
            repeat
                Rows += '[' + Line.DocNo + '|' + Line.Descr + ']';
            until Line.Next() = 0;
        if Triggered.FindSet() then
            repeat
                Rows += '[' + Format(Triggered."Entry No.") + '|' + Triggered."Watched Field" + ']';
            until Triggered.Next() = 0;
        Rows += ' triggers';
        if TriggerLog.FindSet() then
            repeat
                Rows += ' ' + TriggerLog.TriggerName;
            until TriggerLog.Next() = 0;
        Observer.Observe('result', Log.Joined() + ' ' + Rows);
        Line.DeleteAll();
        Triggered.DeleteAll();
        TriggerLog.DeleteAll();
        Commit();
    end;
}
