// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001), LT Y Line (75530), ALT Triggered (60002) with its extension ALTTriggeredOrder.TableExt.al (60024), ALT Trigger Log (60003),
//   the subscribers ALTTableEventSubscriber.al (60016) and ALTGlobalTriggerSubscriber.al (60025); own reports 83927 to 83935
// Probe (al-runner issue 6924): a request page handler types the PRIMARY KEY of the row that the request page shows, then OK or Cancel. Dimensions: a
//   temporary or a database source table; one or two rows; a table with and without its own code; OnModifyRecord that returns true or false; the key
//   alone, with another field before or after it, set back, or set to the key of the second row.
//   The result line has, in order: the controls at the open and after each SetValue (on a database table with the rows and triggers stored at that
//   point); for OnModifyRecord (with the key of xRec), OnQueryClosePage and OnPreReport the fields of Rec and the rows of its table; then the stored
//   rows and the table triggers that ran.
// Results: still measuring (every test ends with Observer.Finish until the values of BC are in).
// Measured elsewhere: the same with a field outside the key (open PR 2814, RequestPageChangedRowSave.al).
// Not measured: a key of more than one typed field, New() on the request page.
// BC versions: 27.5, 28.5, 29.0

// local object: the request page, its source table and its triggers are what is measured
// temporary table without code, one row with a blank key inserted in OnOpenPage
report 83927 "RPT RQK TempPlain"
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
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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
                Rows += '[' + Format(Row.DocNo) + '|' + Row.Descr + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec.DocNo) + '|' + Rec.Descr + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// the same with OnModifyRecord that returns true
report 83928 "RPT RQK TempModifyTrue"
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
        end;

        trigger OnModifyRecord(): Boolean
        begin
            Log.Add('OnModifyRecord x=[' + Format(xRec.DocNo) + '] ' + Shown());
            exit(true);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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
                Rows += '[' + Format(Row.DocNo) + '|' + Row.Descr + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec.DocNo) + '|' + Rec.Descr + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// the same with OnModifyRecord that returns false
report 83929 "RPT RQK TempModifyFalse"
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
        end;

        trigger OnModifyRecord(): Boolean
        begin
            Log.Add('OnModifyRecord x=[' + Format(xRec.DocNo) + '] ' + Shown());
            exit(false);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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
                Rows += '[' + Format(Row.DocNo) + '|' + Row.Descr + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec.DocNo) + '|' + Rec.Descr + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// temporary table without code, OnOpenPage inserts a second row and goes back to the first one
report 83930 "RPT RQK TempTwoRows"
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
            Rec.DocNo := 'P';
            Rec.Descr := 'second';
            Rec.Insert();
            Rec.Init();
            Rec.DocNo := '';
            Rec.Insert();
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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
                Rows += '[' + Format(Row.DocNo) + '|' + Row.Descr + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec.DocNo) + '|' + Rec.Descr + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// temporary table with triggers that write to a log table
report 83931 "RPT RQK TempTableCode"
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
                field(KeyCtl; Rec."Entry No.") { ApplicationArea = All; }
                field(TextCtl; Rec."Watched Field") { ApplicationArea = All; }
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
                Rows += '[' + Format(Row."Entry No.") + '|' + Row."Watched Field" + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec."Entry No.") + '|' + Rec."Watched Field" + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// database table without code, on its only row
report 83932 "RPT RQK DbPlain"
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
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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
                Rows += '[' + Format(Row.DocNo) + '|' + Row.Descr + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec.DocNo) + '|' + Rec.Descr + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// the same with OnModifyRecord that returns true
report 83933 "RPT RQK DbModifyTrue"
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
        end;

        trigger OnModifyRecord(): Boolean
        begin
            Log.Add('OnModifyRecord x=[' + Format(xRec.DocNo) + '] ' + Shown());
            exit(true);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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
                Rows += '[' + Format(Row.DocNo) + '|' + Row.Descr + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec.DocNo) + '|' + Rec.Descr + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// database table without code, with a second row
report 83934 "RPT RQK DbTwoRows"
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
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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
                Rows += '[' + Format(Row.DocNo) + '|' + Row.Descr + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec.DocNo) + '|' + Rec.Descr + '] rows=' + Rows);
    end;
}

// local object: the request page, its source table and its triggers are what is measured
// database table with triggers that write to a log table
report 83935 "RPT RQK DbTableCode"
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
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            exit(true);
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
                Rows += '[' + Format(Row."Entry No.") + '|' + Row."Watched Field" + ']';
            until Row.Next() = 0;
        exit('rec=[' + Format(Rec."Entry No.") + '|' + Rec."Watched Field" + '] rows=' + Rows);
    end;
}

codeunit 83936 "RPT RQK Tests"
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
    procedure RequestPageKey_TempPlain_KeyOnly_OK()
    // CLAIM: temporary table without code, one row with a blank key inserted in OnOpenPage: the key set to a new value, then OK.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPageKey_TempPlain_KeyOnly_Cancel()
    // CLAIM: temporary table without code, one row with a blank key inserted in OnOpenPage: the key set to a new value, then Cancel.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPageKey_TempPlain_KeyThenField_OK()
    // CLAIM: temporary table without code, one row with a blank key inserted in OnOpenPage: the key set to a new value, then another field, then OK.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPageKey_TempPlain_KeyThenField_Cancel()
    // CLAIM: temporary table without code, one row with a blank key inserted in OnOpenPage: the key set to a new value, then another field, then Cancel.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPageKey_TempPlain_FieldThenKey_OK()
    // CLAIM: temporary table without code, one row with a blank key inserted in OnOpenPage: another field set, then the key set to a new value, then OK.
    begin
        Initialize(false);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPageKey_TempPlain_KeyBack_OK()
    // CLAIM: temporary table without code, one row with a blank key inserted in OnOpenPage: the key set to a new value and back, then OK.
    begin
        Initialize(false);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPageKey_TempModifyTrue_KeyOnly_OK()
    // CLAIM: the same with OnModifyRecord that returns true: the key set to a new value, then OK.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPageKey_TempModifyTrue_KeyOnly_Cancel()
    // CLAIM: the same with OnModifyRecord that returns true: the key set to a new value, then Cancel.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPageKey_TempModifyTrue_KeyThenField_OK()
    // CLAIM: the same with OnModifyRecord that returns true: the key set to a new value, then another field, then OK.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPageKey_TempModifyTrue_KeyThenField_Cancel()
    // CLAIM: the same with OnModifyRecord that returns true: the key set to a new value, then another field, then Cancel.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPageKey_TempModifyTrue_FieldThenKey_OK()
    // CLAIM: the same with OnModifyRecord that returns true: another field set, then the key set to a new value, then OK.
    begin
        Initialize(false);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPageKey_TempModifyTrue_KeyBack_OK()
    // CLAIM: the same with OnModifyRecord that returns true: the key set to a new value and back, then OK.
    begin
        Initialize(false);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPageKey_TempModifyFalse_KeyOnly_OK()
    // CLAIM: the same with OnModifyRecord that returns false: the key set to a new value, then OK.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPageKey_TempModifyFalse_KeyOnly_Cancel()
    // CLAIM: the same with OnModifyRecord that returns false: the key set to a new value, then Cancel.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPageKey_TempModifyFalse_KeyThenField_OK()
    // CLAIM: the same with OnModifyRecord that returns false: the key set to a new value, then another field, then OK.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPageKey_TempModifyFalse_KeyThenField_Cancel()
    // CLAIM: the same with OnModifyRecord that returns false: the key set to a new value, then another field, then Cancel.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPageKey_TempModifyFalse_FieldThenKey_OK()
    // CLAIM: the same with OnModifyRecord that returns false: another field set, then the key set to a new value, then OK.
    begin
        Initialize(false);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPageKey_TempModifyFalse_KeyBack_OK()
    // CLAIM: the same with OnModifyRecord that returns false: the key set to a new value and back, then OK.
    begin
        Initialize(false);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_KeyOnly_OK()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: the key set to a new value, then OK.
    begin
        Initialize(true);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_KeyOnly_Cancel()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: the key set to a new value, then Cancel.
    begin
        Initialize(true);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_KeyThenField_OK()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: the key set to a new value, then another field, then OK.
    begin
        Initialize(true);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_KeyThenField_Cancel()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: the key set to a new value, then another field, then Cancel.
    begin
        Initialize(true);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_FieldThenKey_OK()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: another field set, then the key set to a new value, then OK.
    begin
        Initialize(true);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_KeyBack_OK()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: the key set to a new value and back, then OK.
    begin
        Initialize(true);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_KeyTaken_OK()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: the key set to that of the second row, then OK.
    begin
        Initialize(true);
        Change := 'KeyTaken';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_KeyTaken_Cancel()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: the key set to that of the second row, then Cancel.
    begin
        Initialize(true);
        Change := 'KeyTaken';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPageKey_TempTableCode_KeyOnly_OK()
    // CLAIM: temporary table with triggers that write to a log table: the key set to a new value, then OK.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPageKey_TempTableCode_KeyOnly_Cancel()
    // CLAIM: temporary table with triggers that write to a log table: the key set to a new value, then Cancel.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPageKey_TempTableCode_KeyThenField_OK()
    // CLAIM: temporary table with triggers that write to a log table: the key set to a new value, then another field, then OK.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPageKey_TempTableCode_KeyThenField_Cancel()
    // CLAIM: temporary table with triggers that write to a log table: the key set to a new value, then another field, then Cancel.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPageKey_TempTableCode_FieldThenKey_OK()
    // CLAIM: temporary table with triggers that write to a log table: another field set, then the key set to a new value, then OK.
    begin
        Initialize(false);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPageKey_TempTableCode_KeyBack_OK()
    // CLAIM: temporary table with triggers that write to a log table: the key set to a new value and back, then OK.
    begin
        Initialize(false);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPageKey_DbPlain_KeyOnly_OK()
    // CLAIM: database table without code, on its only row: the key set to a new value, then OK.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPageKey_DbPlain_KeyOnly_Cancel()
    // CLAIM: database table without code, on its only row: the key set to a new value, then Cancel.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPageKey_DbPlain_KeyThenField_OK()
    // CLAIM: database table without code, on its only row: the key set to a new value, then another field, then OK.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPageKey_DbPlain_KeyThenField_Cancel()
    // CLAIM: database table without code, on its only row: the key set to a new value, then another field, then Cancel.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPageKey_DbPlain_FieldThenKey_OK()
    // CLAIM: database table without code, on its only row: another field set, then the key set to a new value, then OK.
    begin
        Initialize(false);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPageKey_DbPlain_KeyBack_OK()
    // CLAIM: database table without code, on its only row: the key set to a new value and back, then OK.
    begin
        Initialize(false);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbPlain");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPageKey_DbModifyTrue_KeyOnly_OK()
    // CLAIM: the same with OnModifyRecord that returns true: the key set to a new value, then OK.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPageKey_DbModifyTrue_KeyOnly_Cancel()
    // CLAIM: the same with OnModifyRecord that returns true: the key set to a new value, then Cancel.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPageKey_DbModifyTrue_KeyThenField_OK()
    // CLAIM: the same with OnModifyRecord that returns true: the key set to a new value, then another field, then OK.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPageKey_DbModifyTrue_KeyThenField_Cancel()
    // CLAIM: the same with OnModifyRecord that returns true: the key set to a new value, then another field, then Cancel.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPageKey_DbModifyTrue_FieldThenKey_OK()
    // CLAIM: the same with OnModifyRecord that returns true: another field set, then the key set to a new value, then OK.
    begin
        Initialize(false);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPageKey_DbModifyTrue_KeyBack_OK()
    // CLAIM: the same with OnModifyRecord that returns true: the key set to a new value and back, then OK.
    begin
        Initialize(false);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_KeyOnly_OK()
    // CLAIM: database table without code, with a second row: the key set to a new value, then OK.
    begin
        Initialize(true);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_KeyOnly_Cancel()
    // CLAIM: database table without code, with a second row: the key set to a new value, then Cancel.
    begin
        Initialize(true);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_KeyThenField_OK()
    // CLAIM: database table without code, with a second row: the key set to a new value, then another field, then OK.
    begin
        Initialize(true);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_KeyThenField_Cancel()
    // CLAIM: database table without code, with a second row: the key set to a new value, then another field, then Cancel.
    begin
        Initialize(true);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_FieldThenKey_OK()
    // CLAIM: database table without code, with a second row: another field set, then the key set to a new value, then OK.
    begin
        Initialize(true);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_KeyBack_OK()
    // CLAIM: database table without code, with a second row: the key set to a new value and back, then OK.
    begin
        Initialize(true);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_KeyTaken_OK()
    // CLAIM: database table without code, with a second row: the key set to that of the second row, then OK.
    begin
        Initialize(true);
        Change := 'KeyTaken';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_KeyTaken_Cancel()
    // CLAIM: database table without code, with a second row: the key set to that of the second row, then Cancel.
    begin
        Initialize(true);
        Change := 'KeyTaken';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageKey_DbTableCode_KeyOnly_OK()
    // CLAIM: database table with triggers that write to a log table: the key set to a new value, then OK.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageKey_DbTableCode_KeyOnly_Cancel()
    // CLAIM: database table with triggers that write to a log table: the key set to a new value, then Cancel.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageKey_DbTableCode_KeyThenField_OK()
    // CLAIM: database table with triggers that write to a log table: the key set to a new value, then another field, then OK.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageKey_DbTableCode_KeyThenField_Cancel()
    // CLAIM: database table with triggers that write to a log table: the key set to a new value, then another field, then Cancel.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageKey_DbTableCode_FieldThenKey_OK()
    // CLAIM: database table with triggers that write to a log table: another field set, then the key set to a new value, then OK.
    begin
        Initialize(false);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageKey_DbTableCode_KeyBack_OK()
    // CLAIM: database table with triggers that write to a log table: the key set to a new value and back, then OK.
    begin
        Initialize(false);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTableCode");
        Observer.Observe('result', Result());
        Observer.Finish();
    end;

    [RequestPageHandler]
    procedure TempPlainHandler(var RequestPage: TestRequestPage "RPT RQK TempPlain")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        if Change = 'FieldThenKey' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        RequestPage.KeyCtl.SetValue('N');
        Log.Add('key set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        if Change = 'KeyThenField' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        if Change = 'KeyBack' then begin
            RequestPage.KeyCtl.SetValue('');
            Log.Add('key back [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure TempModifyTrueHandler(var RequestPage: TestRequestPage "RPT RQK TempModifyTrue")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        if Change = 'FieldThenKey' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        RequestPage.KeyCtl.SetValue('N');
        Log.Add('key set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        if Change = 'KeyThenField' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        if Change = 'KeyBack' then begin
            RequestPage.KeyCtl.SetValue('');
            Log.Add('key back [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure TempModifyFalseHandler(var RequestPage: TestRequestPage "RPT RQK TempModifyFalse")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        if Change = 'FieldThenKey' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        RequestPage.KeyCtl.SetValue('N');
        Log.Add('key set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        if Change = 'KeyThenField' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        if Change = 'KeyBack' then begin
            RequestPage.KeyCtl.SetValue('');
            Log.Add('key back [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure TempTwoRowsHandler(var RequestPage: TestRequestPage "RPT RQK TempTwoRows")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        if Change = 'FieldThenKey' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        if Change = 'KeyTaken' then
            RequestPage.KeyCtl.SetValue('P')
        else
            RequestPage.KeyCtl.SetValue('N');
        Log.Add('key set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        if Change = 'KeyThenField' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        if Change = 'KeyBack' then begin
            RequestPage.KeyCtl.SetValue('');
            Log.Add('key back [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure TempTableCodeHandler(var RequestPage: TestRequestPage "RPT RQK TempTableCode")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        if Change = 'FieldThenKey' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        RequestPage.KeyCtl.SetValue(9);
        Log.Add('key set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        if Change = 'KeyThenField' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        if Change = 'KeyBack' then begin
            RequestPage.KeyCtl.SetValue(0);
            Log.Add('key back [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        end;
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure DbPlainHandler(var RequestPage: TestRequestPage "RPT RQK DbPlain")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        if Change = 'FieldThenKey' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        end;
        RequestPage.KeyCtl.SetValue('N');
        Log.Add('key set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        if Change = 'KeyThenField' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        end;
        if Change = 'KeyBack' then begin
            RequestPage.KeyCtl.SetValue('A');
            Log.Add('key back [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        end;
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure DbModifyTrueHandler(var RequestPage: TestRequestPage "RPT RQK DbModifyTrue")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        if Change = 'FieldThenKey' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        end;
        RequestPage.KeyCtl.SetValue('N');
        Log.Add('key set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        if Change = 'KeyThenField' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        end;
        if Change = 'KeyBack' then begin
            RequestPage.KeyCtl.SetValue('A');
            Log.Add('key back [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        end;
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure DbTwoRowsHandler(var RequestPage: TestRequestPage "RPT RQK DbTwoRows")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        if Change = 'FieldThenKey' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        end;
        if Change = 'KeyTaken' then
            RequestPage.KeyCtl.SetValue('P')
        else
            RequestPage.KeyCtl.SetValue('N');
        Log.Add('key set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        if Change = 'KeyThenField' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        end;
        if Change = 'KeyBack' then begin
            RequestPage.KeyCtl.SetValue('A');
            Log.Add('key back [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        end;
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure DbTableCodeHandler(var RequestPage: TestRequestPage "RPT RQK DbTableCode")
    begin
        Log.Add('opened [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']');
        if Change = 'FieldThenKey' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        end;
        RequestPage.KeyCtl.SetValue(9);
        Log.Add('key set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        if Change = 'KeyThenField' then begin
            RequestPage.TextCtl.SetValue('typed');
            Log.Add('field set [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        end;
        if Change = 'KeyBack' then begin
            RequestPage.KeyCtl.SetValue(1);
            Log.Add('key back [' + RequestPage.KeyCtl.Value() + '|' + RequestPage.TextCtl.Value() + ']' + ' ' + Stored());
        end;
        if CloseWith = 'OK' then
            RequestPage.OK().Invoke()
        else
            RequestPage.Cancel().Invoke();
    end;

    local procedure Initialize(SecondRow: Boolean)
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
        if SecondRow then begin
            Line.DocNo := 'P';
            Line.Descr := 'second';
            Line.Insert();
        end;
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
                Text += '[' + Line.DocNo + '|' + Line.Descr + ']';
            until Line.Next() = 0;
        if Triggered.FindSet() then
            repeat
                Text += '[' + Format(Triggered."Entry No.") + '|' + Triggered."Watched Field" + ']';
            until Triggered.Next() = 0;
        Text += ' triggers';
        if TriggerLog.FindSet() then
            repeat
                Text += ' ' + TriggerLog.TriggerName;
            until TriggerLog.Next() = 0;
    end;
}
