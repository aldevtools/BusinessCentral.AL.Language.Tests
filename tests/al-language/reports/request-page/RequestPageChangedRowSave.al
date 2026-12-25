// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001), LT Y Line (75530), ALT Triggered (60002), ALT Trigger Log (60003); own reports 81430 - 81438, 81440 and 81441
// Probe (al-runner issue 6924): what OK and Cancel do with a row that a request page handler changed. Dimensions: a temporary source table, with
//   and without a row; a database table; a table with and without its own code; OnModifyRecord that returns true or false; ModifyAllowed = false.
//   The result line has, in order: what the controls showed at the open; 'set', logged by the handler after its last SetValue and before OK or
//   Cancel, on a database table with the rows and triggers stored at that point; for OnModifyRecord, OnQueryClosePage, OnClosePage and OnPreReport the
//   fields of Rec and the rows of its table; then the stored rows and the table triggers that ran.
//   Codeunit 60025 "ALT Global Trigger Sub" turns on the global triggers for table ALT Triggered, so the DbTableCode tests also log
//   OnGlobalModify and the like.
// Results: still measuring (every test ends with Observer.Finish until the values of BC are in).
// Already pinned elsewhere: OK on a database row of a table without code (RsRequestPageRec.al, YRequestPage.al), here as a control; the page
//   triggers of a report extension (Y80ReportExtRequestPage.al).
// Not measured: a table extension trigger or an event subscriber on the table, two rows and a move between them, New() on the request page.
// BC versions: 27, 28, 29

// local object: the request page, its source table and its triggers are what is measured
// temporary table without code, row with a blank key inserted in OnOpenPage
report 81430 "RPT RQS TempPlain"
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
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
                field(NumberCtl; Rec.Amount) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.Insert();
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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
                Rows += '[' + Row.Descr + '|' + Format(Row.Amount) + ']';
            until Row.Next() = 0;
        exit('rec=[' + Rec.Descr + '|' + Format(Rec.Amount) + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// the same with OnModifyRecord that returns true
report 81431 "RPT RQS TempModifyTrue"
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
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
                field(NumberCtl; Rec.Amount) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.Insert();
        end;

        trigger OnModifyRecord(): Boolean
        begin
            Log.Add('OnModifyRecord ' + Shown());
            exit(true);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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
                Rows += '[' + Row.Descr + '|' + Format(Row.Amount) + ']';
            until Row.Next() = 0;
        exit('rec=[' + Rec.Descr + '|' + Format(Rec.Amount) + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// the same with OnModifyRecord that returns false
report 81432 "RPT RQS TempModifyFalse"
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
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
                field(NumberCtl; Rec.Amount) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.Insert();
        end;

        trigger OnModifyRecord(): Boolean
        begin
            Log.Add('OnModifyRecord ' + Shown());
            exit(false);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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
                Rows += '[' + Row.Descr + '|' + Format(Row.Amount) + ']';
            until Row.Next() = 0;
        exit('rec=[' + Rec.Descr + '|' + Format(Rec.Amount) + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// the same with ModifyAllowed = false
report 81433 "RPT RQS TempLocked"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT Y Line";
        SourceTableTemporary = true;
        ModifyAllowed = false;

        layout
        {
            area(Content)
            {
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
                field(NumberCtl; Rec.Amount) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.Insert();
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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
                Rows += '[' + Row.Descr + '|' + Format(Row.Amount) + ']';
            until Row.Next() = 0;
        exit('rec=[' + Rec.Descr + '|' + Format(Rec.Amount) + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// temporary table, OnOpenPage inserts no row
report 81434 "RPT RQS TempNoRow"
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
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
                field(NumberCtl; Rec.Amount) { ApplicationArea = All; }
            }
        }

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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
                Rows += '[' + Row.Descr + '|' + Format(Row.Amount) + ']';
            until Row.Next() = 0;
        exit('rec=[' + Rec.Descr + '|' + Format(Rec.Amount) + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// temporary table with OnModify and a field OnValidate that write to a log table
report 81435 "RPT RQS TempTableCode"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "ALT Triggered";
        SourceTableTemporary = true;

        layout
        {
            area(Content)
            {
                field(TextCtl; Rec."Watched Field") { ApplicationArea = All; }
                field(NumberCtl; Rec."Value") { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.Insert();
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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

    // The fields of Rec, then the rows of its table, read through a second variable.
    local procedure Shown(): Text
    var
        Row: Record "ALT Triggered" temporary;
        Rows: Text;
    begin
        Row.Copy(Rec, true);
        Row.Reset();
        if Row.FindSet() then
            repeat
                Rows += '[' + Row."Watched Field" + '|' + Format(Row."Value") + ']';
            until Row.Next() = 0;
        exit('rec=[' + Rec."Watched Field" + '|' + Format(Rec."Value") + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// database table with the same code, on a stored row
report 81436 "RPT RQS DbTableCode"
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
                field(TextCtl; Rec."Watched Field") { ApplicationArea = All; }
                field(NumberCtl; Rec."Value") { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Get(1);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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

    // The fields of Rec, then the rows of its table, read through a second variable.
    local procedure Shown(): Text
    var
        Row: Record "ALT Triggered";
        Rows: Text;
    begin
        if Row.FindSet() then
            repeat
                Rows += '[' + Row."Watched Field" + '|' + Format(Row."Value") + ']';
            until Row.Next() = 0;
        exit('rec=[' + Rec."Watched Field" + '|' + Format(Rec."Value") + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// database table without code, OnModifyRecord returns false
report 81437 "RPT RQS DbModifyFalse"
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
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
                field(NumberCtl; Rec.Amount) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Get('A', 0);
        end;

        trigger OnModifyRecord(): Boolean
        begin
            Log.Add('OnModifyRecord ' + Shown());
            exit(false);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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

    // The fields of Rec, then the rows of its table, read through a second variable.
    local procedure Shown(): Text
    var
        Row: Record "LT Y Line";
        Rows: Text;
    begin
        if Row.FindSet() then
            repeat
                Rows += '[' + Row.Descr + '|' + Format(Row.Amount) + ']';
            until Row.Next() = 0;
        exit('rec=[' + Rec.Descr + '|' + Format(Rec.Amount) + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// database table without code (control)
report 81438 "RPT RQS DbPlain"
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
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
                field(NumberCtl; Rec.Amount) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Get('A', 0);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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

    // The fields of Rec, then the rows of its table, read through a second variable.
    local procedure Shown(): Text
    var
        Row: Record "LT Y Line";
        Rows: Text;
    begin
        if Row.FindSet() then
            repeat
                Rows += '[' + Row.Descr + '|' + Format(Row.Amount) + ']';
            until Row.Next() = 0;
        exit('rec=[' + Rec.Descr + '|' + Format(Rec.Amount) + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// database table without code, OnModifyRecord returns true
report 81440 "RPT RQS DbModifyTrue"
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
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
                field(NumberCtl; Rec.Amount) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Get('A', 0);
        end;

        trigger OnModifyRecord(): Boolean
        begin
            Log.Add('OnModifyRecord ' + Shown());
            exit(true);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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

    // The fields of Rec, then the rows of its table, read through a second variable.
    local procedure Shown(): Text
    var
        Row: Record "LT Y Line";
        Rows: Text;
    begin
        if Row.FindSet() then
            repeat
                Rows += '[' + Row.Descr + '|' + Format(Row.Amount) + ']';
            until Row.Next() = 0;
        exit('rec=[' + Rec.Descr + '|' + Format(Rec.Amount) + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// database table without code, ModifyAllowed = false
report 81441 "RPT RQS DbLocked"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
        SourceTable = "LT Y Line";
        ModifyAllowed = false;

        layout
        {
            area(Content)
            {
                field(TextCtl; Rec.Descr) { ApplicationArea = All; }
                field(NumberCtl; Rec.Amount) { ApplicationArea = All; }
            }
        }

        trigger OnOpenPage()
        begin
            Rec.Get('A', 0);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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

    // The fields of Rec, then the rows of its table, read through a second variable.
    local procedure Shown(): Text
    var
        Row: Record "LT Y Line";
        Rows: Text;
    begin
        if Row.FindSet() then
            repeat
                Rows += '[' + Row.Descr + '|' + Format(Row.Amount) + ']';
            until Row.Next() = 0;
        exit('rec=[' + Rec.Descr + '|' + Format(Rec.Amount) + '] rows=' + Rows);
    end;
}

codeunit 81439 "RPT RQS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Change: Text;
        CloseWith: Text;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPage_TempPlain_Run_SetOne_OK()
    // CLAIM: Report.Run: temporary table without code, row with a blank key inserted in OnOpenPage; one field set, then OK.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPage_TempPlain_Run_SetOne_Cancel()
    // CLAIM: Report.Run: temporary table without code, row with a blank key inserted in OnOpenPage; one field set, then Cancel.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS TempPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPage_TempPlain_Run_SetTwo_OK()
    // CLAIM: Report.Run: temporary table without code, row with a blank key inserted in OnOpenPage; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPage_TempPlain_Run_SetTwo_Cancel()
    // CLAIM: Report.Run: temporary table without code, row with a blank key inserted in OnOpenPage; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS TempPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPage_TempPlain_Run_SetBack_OK()
    // CLAIM: Report.Run: temporary table without code, row with a blank key inserted in OnOpenPage; a field set and set back to its first value, then OK.
    begin
        Initialize();
        Change := 'SetBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPage_TempPlain_Run_Untouched_OK()
    // CLAIM: Report.Run: temporary table without code, row with a blank key inserted in OnOpenPage; no field set, then OK.
    begin
        Initialize();
        Change := 'Untouched';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPage_TempPlain_RunRequestPage_SetTwo_OK()
    // CLAIM: Report.RunRequestPage: temporary table without code, row with a blank key inserted in OnOpenPage; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS TempPlain") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPage_TempPlain_RunRequestPage_SetTwo_Cancel()
    // CLAIM: Report.RunRequestPage: temporary table without code, row with a blank key inserted in OnOpenPage; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS TempPlain") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPage_TempModifyTrue_Run_SetOne_OK()
    // CLAIM: Report.Run: the same with OnModifyRecord that returns true; one field set, then OK.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPage_TempModifyTrue_Run_SetOne_Cancel()
    // CLAIM: Report.Run: the same with OnModifyRecord that returns true; one field set, then Cancel.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPage_TempModifyTrue_Run_SetTwo_OK()
    // CLAIM: Report.Run: the same with OnModifyRecord that returns true; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPage_TempModifyTrue_Run_SetTwo_Cancel()
    // CLAIM: Report.Run: the same with OnModifyRecord that returns true; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPage_TempModifyTrue_Run_SetBack_OK()
    // CLAIM: Report.Run: the same with OnModifyRecord that returns true; a field set and set back to its first value, then OK.
    begin
        Initialize();
        Change := 'SetBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPage_TempModifyTrue_Run_Untouched_OK()
    // CLAIM: Report.Run: the same with OnModifyRecord that returns true; no field set, then OK.
    begin
        Initialize();
        Change := 'Untouched';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPage_TempModifyTrue_RunRequestPage_SetTwo_OK()
    // CLAIM: Report.RunRequestPage: the same with OnModifyRecord that returns true; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS TempModifyTrue") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPage_TempModifyTrue_RunRequestPage_SetTwo_Cancel()
    // CLAIM: Report.RunRequestPage: the same with OnModifyRecord that returns true; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS TempModifyTrue") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPage_TempModifyFalse_Run_SetOne_OK()
    // CLAIM: Report.Run: the same with OnModifyRecord that returns false; one field set, then OK.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPage_TempModifyFalse_Run_SetOne_Cancel()
    // CLAIM: Report.Run: the same with OnModifyRecord that returns false; one field set, then Cancel.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPage_TempModifyFalse_Run_SetTwo_OK()
    // CLAIM: Report.Run: the same with OnModifyRecord that returns false; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPage_TempModifyFalse_Run_SetTwo_Cancel()
    // CLAIM: Report.Run: the same with OnModifyRecord that returns false; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPage_TempModifyFalse_Run_SetBack_OK()
    // CLAIM: Report.Run: the same with OnModifyRecord that returns false; a field set and set back to its first value, then OK.
    begin
        Initialize();
        Change := 'SetBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPage_TempModifyFalse_Run_Untouched_OK()
    // CLAIM: Report.Run: the same with OnModifyRecord that returns false; no field set, then OK.
    begin
        Initialize();
        Change := 'Untouched';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPage_TempModifyFalse_RunRequestPage_SetTwo_OK()
    // CLAIM: Report.RunRequestPage: the same with OnModifyRecord that returns false; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS TempModifyFalse") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPage_TempModifyFalse_RunRequestPage_SetTwo_Cancel()
    // CLAIM: Report.RunRequestPage: the same with OnModifyRecord that returns false; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS TempModifyFalse") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempLockedHandler')]
    procedure RequestPage_TempLocked_Run_SetOne_OK()
    // CLAIM: Report.Run: the same with ModifyAllowed = false; one field set, then OK.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempLocked");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempLockedHandler')]
    procedure RequestPage_TempLocked_Run_SetOne_Cancel()
    // CLAIM: Report.Run: the same with ModifyAllowed = false; one field set, then Cancel.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS TempLocked");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempLockedHandler')]
    procedure RequestPage_TempLocked_Run_SetTwo_OK()
    // CLAIM: Report.Run: the same with ModifyAllowed = false; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempLocked");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempLockedHandler')]
    procedure RequestPage_TempLocked_Run_SetTwo_Cancel()
    // CLAIM: Report.Run: the same with ModifyAllowed = false; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS TempLocked");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempLockedHandler')]
    procedure RequestPage_TempLocked_Run_SetBack_OK()
    // CLAIM: Report.Run: the same with ModifyAllowed = false; a field set and set back to its first value, then OK.
    begin
        Initialize();
        Change := 'SetBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempLocked");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempLockedHandler')]
    procedure RequestPage_TempLocked_Run_Untouched_OK()
    // CLAIM: Report.Run: the same with ModifyAllowed = false; no field set, then OK.
    begin
        Initialize();
        Change := 'Untouched';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempLocked");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempLockedHandler')]
    procedure RequestPage_TempLocked_RunRequestPage_SetTwo_OK()
    // CLAIM: Report.RunRequestPage: the same with ModifyAllowed = false; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS TempLocked") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempLockedHandler')]
    procedure RequestPage_TempLocked_RunRequestPage_SetTwo_Cancel()
    // CLAIM: Report.RunRequestPage: the same with ModifyAllowed = false; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS TempLocked") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempNoRowHandler')]
    procedure RequestPage_TempNoRow_Run_SetOne_OK()
    // CLAIM: Report.Run: temporary table, OnOpenPage inserts no row; one field set, then OK.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempNoRow");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempNoRowHandler')]
    procedure RequestPage_TempNoRow_Run_SetOne_Cancel()
    // CLAIM: Report.Run: temporary table, OnOpenPage inserts no row; one field set, then Cancel.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS TempNoRow");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempNoRowHandler')]
    procedure RequestPage_TempNoRow_Run_SetTwo_OK()
    // CLAIM: Report.Run: temporary table, OnOpenPage inserts no row; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempNoRow");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempNoRowHandler')]
    procedure RequestPage_TempNoRow_Run_SetTwo_Cancel()
    // CLAIM: Report.Run: temporary table, OnOpenPage inserts no row; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS TempNoRow");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempNoRowHandler')]
    procedure RequestPage_TempNoRow_Run_SetBack_OK()
    // CLAIM: Report.Run: temporary table, OnOpenPage inserts no row; a field set and set back to its first value, then OK.
    begin
        Initialize();
        Change := 'SetBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempNoRow");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempNoRowHandler')]
    procedure RequestPage_TempNoRow_Run_Untouched_OK()
    // CLAIM: Report.Run: temporary table, OnOpenPage inserts no row; no field set, then OK.
    begin
        Initialize();
        Change := 'Untouched';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempNoRow");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempNoRowHandler')]
    procedure RequestPage_TempNoRow_RunRequestPage_SetTwo_OK()
    // CLAIM: Report.RunRequestPage: temporary table, OnOpenPage inserts no row; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS TempNoRow") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempNoRowHandler')]
    procedure RequestPage_TempNoRow_RunRequestPage_SetTwo_Cancel()
    // CLAIM: Report.RunRequestPage: temporary table, OnOpenPage inserts no row; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS TempNoRow") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPage_TempTableCode_Run_SetOne_OK()
    // CLAIM: Report.Run: temporary table with OnModify and a field OnValidate that write to a log table; one field set, then OK.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPage_TempTableCode_Run_SetOne_Cancel()
    // CLAIM: Report.Run: temporary table with OnModify and a field OnValidate that write to a log table; one field set, then Cancel.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS TempTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPage_TempTableCode_Run_SetTwo_OK()
    // CLAIM: Report.Run: temporary table with OnModify and a field OnValidate that write to a log table; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPage_TempTableCode_Run_SetTwo_Cancel()
    // CLAIM: Report.Run: temporary table with OnModify and a field OnValidate that write to a log table; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS TempTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPage_TempTableCode_Run_SetBack_OK()
    // CLAIM: Report.Run: temporary table with OnModify and a field OnValidate that write to a log table; a field set and set back to its first value, then OK.
    begin
        Initialize();
        Change := 'SetBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPage_TempTableCode_Run_Untouched_OK()
    // CLAIM: Report.Run: temporary table with OnModify and a field OnValidate that write to a log table; no field set, then OK.
    begin
        Initialize();
        Change := 'Untouched';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS TempTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPage_TempTableCode_RunRequestPage_SetTwo_OK()
    // CLAIM: Report.RunRequestPage: temporary table with OnModify and a field OnValidate that write to a log table; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS TempTableCode") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPage_TempTableCode_RunRequestPage_SetTwo_Cancel()
    // CLAIM: Report.RunRequestPage: temporary table with OnModify and a field OnValidate that write to a log table; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS TempTableCode") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPage_DbTableCode_Run_SetOne_OK()
    // CLAIM: Report.Run: database table with the same code, on a stored row; one field set, then OK.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPage_DbTableCode_Run_SetOne_Cancel()
    // CLAIM: Report.Run: database table with the same code, on a stored row; one field set, then Cancel.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS DbTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPage_DbTableCode_Run_SetTwo_OK()
    // CLAIM: Report.Run: database table with the same code, on a stored row; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPage_DbTableCode_Run_SetTwo_Cancel()
    // CLAIM: Report.Run: database table with the same code, on a stored row; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS DbTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPage_DbTableCode_Run_SetBack_OK()
    // CLAIM: Report.Run: database table with the same code, on a stored row; a field set and set back to its first value, then OK.
    begin
        Initialize();
        Change := 'SetBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPage_DbTableCode_Run_Untouched_OK()
    // CLAIM: Report.Run: database table with the same code, on a stored row; no field set, then OK.
    begin
        Initialize();
        Change := 'Untouched';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPage_DbTableCode_RunRequestPage_SetTwo_OK()
    // CLAIM: Report.RunRequestPage: database table with the same code, on a stored row; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS DbTableCode") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPage_DbTableCode_RunRequestPage_SetTwo_Cancel()
    // CLAIM: Report.RunRequestPage: database table with the same code, on a stored row; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS DbTableCode") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyFalseHandler')]
    procedure RequestPage_DbModifyFalse_Run_SetOne_OK()
    // CLAIM: Report.Run: database table without code, OnModifyRecord returns false; one field set, then OK.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyFalseHandler')]
    procedure RequestPage_DbModifyFalse_Run_SetOne_Cancel()
    // CLAIM: Report.Run: database table without code, OnModifyRecord returns false; one field set, then Cancel.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS DbModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyFalseHandler')]
    procedure RequestPage_DbModifyFalse_Run_SetTwo_OK()
    // CLAIM: Report.Run: database table without code, OnModifyRecord returns false; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyFalseHandler')]
    procedure RequestPage_DbModifyFalse_Run_SetTwo_Cancel()
    // CLAIM: Report.Run: database table without code, OnModifyRecord returns false; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS DbModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyFalseHandler')]
    procedure RequestPage_DbModifyFalse_Run_SetBack_OK()
    // CLAIM: Report.Run: database table without code, OnModifyRecord returns false; a field set and set back to its first value, then OK.
    begin
        Initialize();
        Change := 'SetBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyFalseHandler')]
    procedure RequestPage_DbModifyFalse_Run_Untouched_OK()
    // CLAIM: Report.Run: database table without code, OnModifyRecord returns false; no field set, then OK.
    begin
        Initialize();
        Change := 'Untouched';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyFalseHandler')]
    procedure RequestPage_DbModifyFalse_RunRequestPage_SetTwo_OK()
    // CLAIM: Report.RunRequestPage: database table without code, OnModifyRecord returns false; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS DbModifyFalse") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyFalseHandler')]
    procedure RequestPage_DbModifyFalse_RunRequestPage_SetTwo_Cancel()
    // CLAIM: Report.RunRequestPage: database table without code, OnModifyRecord returns false; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS DbModifyFalse") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPage_DbPlain_Run_SetOne_OK()
    // CLAIM: Report.Run: database table without code (control); one field set, then OK.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPage_DbPlain_Run_SetOne_Cancel()
    // CLAIM: Report.Run: database table without code (control); one field set, then Cancel.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS DbPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPage_DbPlain_Run_SetTwo_OK()
    // CLAIM: Report.Run: database table without code (control); two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPage_DbPlain_Run_SetTwo_Cancel()
    // CLAIM: Report.Run: database table without code (control); two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS DbPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPage_DbPlain_Run_SetBack_OK()
    // CLAIM: Report.Run: database table without code (control); a field set and set back to its first value, then OK.
    begin
        Initialize();
        Change := 'SetBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPage_DbPlain_Run_Untouched_OK()
    // CLAIM: Report.Run: database table without code (control); no field set, then OK.
    begin
        Initialize();
        Change := 'Untouched';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPage_DbPlain_RunRequestPage_SetTwo_OK()
    // CLAIM: Report.RunRequestPage: database table without code (control); two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS DbPlain") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPage_DbPlain_RunRequestPage_SetTwo_Cancel()
    // CLAIM: Report.RunRequestPage: database table without code (control); two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS DbPlain") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPage_DbModifyTrue_Run_SetOne_OK()
    // CLAIM: Report.Run: database table without code, OnModifyRecord returns true; one field set, then OK.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPage_DbModifyTrue_Run_SetOne_Cancel()
    // CLAIM: Report.Run: database table without code, OnModifyRecord returns true; one field set, then Cancel.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPage_DbModifyTrue_Run_SetTwo_OK()
    // CLAIM: Report.Run: database table without code, OnModifyRecord returns true; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPage_DbModifyTrue_Run_SetTwo_Cancel()
    // CLAIM: Report.Run: database table without code, OnModifyRecord returns true; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPage_DbModifyTrue_Run_SetBack_OK()
    // CLAIM: Report.Run: database table without code, OnModifyRecord returns true; a field set and set back to its first value, then OK.
    begin
        Initialize();
        Change := 'SetBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPage_DbModifyTrue_Run_Untouched_OK()
    // CLAIM: Report.Run: database table without code, OnModifyRecord returns true; no field set, then OK.
    begin
        Initialize();
        Change := 'Untouched';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPage_DbModifyTrue_RunRequestPage_SetTwo_OK()
    // CLAIM: Report.RunRequestPage: database table without code, OnModifyRecord returns true; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS DbModifyTrue") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPage_DbModifyTrue_RunRequestPage_SetTwo_Cancel()
    // CLAIM: Report.RunRequestPage: database table without code, OnModifyRecord returns true; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS DbModifyTrue") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbLockedHandler')]
    procedure RequestPage_DbLocked_Run_SetOne_OK()
    // CLAIM: Report.Run: database table without code, ModifyAllowed = false; one field set, then OK.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbLocked");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbLockedHandler')]
    procedure RequestPage_DbLocked_Run_SetOne_Cancel()
    // CLAIM: Report.Run: database table without code, ModifyAllowed = false; one field set, then Cancel.
    begin
        Initialize();
        Change := 'SetOne';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS DbLocked");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbLockedHandler')]
    procedure RequestPage_DbLocked_Run_SetTwo_OK()
    // CLAIM: Report.Run: database table without code, ModifyAllowed = false; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbLocked");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbLockedHandler')]
    procedure RequestPage_DbLocked_Run_SetTwo_Cancel()
    // CLAIM: Report.Run: database table without code, ModifyAllowed = false; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQS DbLocked");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbLockedHandler')]
    procedure RequestPage_DbLocked_Run_SetBack_OK()
    // CLAIM: Report.Run: database table without code, ModifyAllowed = false; a field set and set back to its first value, then OK.
    begin
        Initialize();
        Change := 'SetBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbLocked");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbLockedHandler')]
    procedure RequestPage_DbLocked_Run_Untouched_OK()
    // CLAIM: Report.Run: database table without code, ModifyAllowed = false; no field set, then OK.
    begin
        Initialize();
        Change := 'Untouched';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQS DbLocked");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbLockedHandler')]
    procedure RequestPage_DbLocked_RunRequestPage_SetTwo_OK()
    // CLAIM: Report.RunRequestPage: database table without code, ModifyAllowed = false; two fields set, then OK (the blocker).
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'OK';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS DbLocked") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbLockedHandler')]
    procedure RequestPage_DbLocked_RunRequestPage_SetTwo_Cancel()
    // CLAIM: Report.RunRequestPage: database table without code, ModifyAllowed = false; two fields set, then Cancel.
    begin
        Initialize();
        Change := 'SetTwo';
        CloseWith := 'Cancel';
        Log.Add('returned text ' + Format(Report.RunRequestPage(Report::"RPT RQS DbLocked") <> ''));
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [RequestPageHandler]
    procedure TempPlainHandler(var RequestPage: TestRequestPage "RPT RQS TempPlain")
    begin
        Log.Add('opened [' + RequestPage.TextCtl.Value() + '|' + RequestPage.NumberCtl.Value() + ']');
        if Change <> 'Untouched' then
            RequestPage.TextCtl.SetValue('typed');
        if Change = 'SetTwo' then
            RequestPage.NumberCtl.SetValue(7);
        if Change = 'SetBack' then
            RequestPage.TextCtl.SetValue('');
        Log.Add('set');
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure TempModifyTrueHandler(var RequestPage: TestRequestPage "RPT RQS TempModifyTrue")
    begin
        Log.Add('opened [' + RequestPage.TextCtl.Value() + '|' + RequestPage.NumberCtl.Value() + ']');
        if Change <> 'Untouched' then
            RequestPage.TextCtl.SetValue('typed');
        if Change = 'SetTwo' then
            RequestPage.NumberCtl.SetValue(7);
        if Change = 'SetBack' then
            RequestPage.TextCtl.SetValue('');
        Log.Add('set');
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure TempModifyFalseHandler(var RequestPage: TestRequestPage "RPT RQS TempModifyFalse")
    begin
        Log.Add('opened [' + RequestPage.TextCtl.Value() + '|' + RequestPage.NumberCtl.Value() + ']');
        if Change <> 'Untouched' then
            RequestPage.TextCtl.SetValue('typed');
        if Change = 'SetTwo' then
            RequestPage.NumberCtl.SetValue(7);
        if Change = 'SetBack' then
            RequestPage.TextCtl.SetValue('');
        Log.Add('set');
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure TempLockedHandler(var RequestPage: TestRequestPage "RPT RQS TempLocked")
    begin
        Log.Add('opened [' + RequestPage.TextCtl.Value() + '|' + RequestPage.NumberCtl.Value() + ']');
        if Change <> 'Untouched' then
            RequestPage.TextCtl.SetValue('typed');
        if Change = 'SetTwo' then
            RequestPage.NumberCtl.SetValue(7);
        if Change = 'SetBack' then
            RequestPage.TextCtl.SetValue('');
        Log.Add('set');
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure TempNoRowHandler(var RequestPage: TestRequestPage "RPT RQS TempNoRow")
    begin
        Log.Add('opened [' + RequestPage.TextCtl.Value() + '|' + RequestPage.NumberCtl.Value() + ']');
        if Change <> 'Untouched' then
            RequestPage.TextCtl.SetValue('typed');
        if Change = 'SetTwo' then
            RequestPage.NumberCtl.SetValue(7);
        if Change = 'SetBack' then
            RequestPage.TextCtl.SetValue('');
        Log.Add('set');
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure TempTableCodeHandler(var RequestPage: TestRequestPage "RPT RQS TempTableCode")
    begin
        Log.Add('opened [' + RequestPage.TextCtl.Value() + '|' + RequestPage.NumberCtl.Value() + ']');
        if Change <> 'Untouched' then
            RequestPage.TextCtl.SetValue('typed');
        if Change = 'SetTwo' then
            RequestPage.NumberCtl.SetValue(7);
        if Change = 'SetBack' then
            RequestPage.TextCtl.SetValue('');
        Log.Add('set');
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure DbTableCodeHandler(var RequestPage: TestRequestPage "RPT RQS DbTableCode")
    begin
        Log.Add('opened [' + RequestPage.TextCtl.Value() + '|' + RequestPage.NumberCtl.Value() + ']');
        if Change <> 'Untouched' then
            RequestPage.TextCtl.SetValue('typed');
        if Change = 'SetTwo' then
            RequestPage.NumberCtl.SetValue(7);
        if Change = 'SetBack' then
            RequestPage.TextCtl.SetValue('stored');
        Log.Add('set ' + Stored());
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure DbModifyFalseHandler(var RequestPage: TestRequestPage "RPT RQS DbModifyFalse")
    begin
        Log.Add('opened [' + RequestPage.TextCtl.Value() + '|' + RequestPage.NumberCtl.Value() + ']');
        if Change <> 'Untouched' then
            RequestPage.TextCtl.SetValue('typed');
        if Change = 'SetTwo' then
            RequestPage.NumberCtl.SetValue(7);
        if Change = 'SetBack' then
            RequestPage.TextCtl.SetValue('stored');
        Log.Add('set ' + Stored());
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure DbPlainHandler(var RequestPage: TestRequestPage "RPT RQS DbPlain")
    begin
        Log.Add('opened [' + RequestPage.TextCtl.Value() + '|' + RequestPage.NumberCtl.Value() + ']');
        if Change <> 'Untouched' then
            RequestPage.TextCtl.SetValue('typed');
        if Change = 'SetTwo' then
            RequestPage.NumberCtl.SetValue(7);
        if Change = 'SetBack' then
            RequestPage.TextCtl.SetValue('stored');
        Log.Add('set ' + Stored());
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure DbModifyTrueHandler(var RequestPage: TestRequestPage "RPT RQS DbModifyTrue")
    begin
        Log.Add('opened [' + RequestPage.TextCtl.Value() + '|' + RequestPage.NumberCtl.Value() + ']');
        if Change <> 'Untouched' then
            RequestPage.TextCtl.SetValue('typed');
        if Change = 'SetTwo' then
            RequestPage.NumberCtl.SetValue(7);
        if Change = 'SetBack' then
            RequestPage.TextCtl.SetValue('stored');
        Log.Add('set ' + Stored());
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure DbLockedHandler(var RequestPage: TestRequestPage "RPT RQS DbLocked")
    begin
        Log.Add('opened [' + RequestPage.TextCtl.Value() + '|' + RequestPage.NumberCtl.Value() + ']');
        if Change <> 'Untouched' then
            RequestPage.TextCtl.SetValue('typed');
        if Change = 'SetTwo' then
            RequestPage.NumberCtl.SetValue(7);
        if Change = 'SetBack' then
            RequestPage.TextCtl.SetValue('stored');
        Log.Add('set ' + Stored());
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    local procedure Initialize()
    var
        Line: Record "LT Y Line";
        Triggered: Record "ALT Triggered";
        TriggerLog: Record "ALT Trigger Log";
    begin
        Clear(Observer);
        Log.Reset();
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
    end;

    // The trace, then the stored rows and the triggers of the table that ran.
    local procedure Result() Text: Text
    var
        Line: Record "LT Y Line";
        Triggered: Record "ALT Triggered";
        TriggerLog: Record "ALT Trigger Log";
    begin
        Text := Log.Joined() + ' ' + Stored();
        Line.DeleteAll();
        Triggered.DeleteAll();
        TriggerLog.DeleteAll();
        Commit();
    end;

    // The stored rows and the table triggers that ran so far; it changes nothing.
    local procedure Stored() Text: Text
    var
        Line: Record "LT Y Line";
        Triggered: Record "ALT Triggered";
        TriggerLog: Record "ALT Trigger Log";
    begin
        Text := 'stored';
        if Line.FindSet() then
            repeat
                Text += '[' + Line.Descr + '|' + Format(Line.Amount) + ']';
            until Line.Next() = 0;
        if Triggered.FindSet() then
            repeat
                Text += '[' + Triggered."Watched Field" + '|' + Format(Triggered.Value) + ']';
            until Triggered.Next() = 0;
        Text += ' triggers';
        if TriggerLog.FindSet() then
            repeat
                Text += ' ' + TriggerLog.TriggerName;
            until TriggerLog.Next() = 0;
    end;
}
