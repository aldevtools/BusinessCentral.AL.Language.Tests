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
// Results (the same on 27.5, 28.5 and 29.0): on a database table nothing is written while the handler types (the temporary cells read the rows only from
//   the close on). The row is written when the page closes, before OnQueryClosePage,
//   with OK and with Cancel. A new key is a rename: the row moves to the typed key with the other typed field, the rename triggers of the table run, its
//   modify triggers do not, and OnModifyRecord of the page does not run (so its false stops nothing). A key set back to its old value is a modify:
//   OnModifyRecord and the modify triggers run. The key of another row gives no error in the test: both rows stay as they were; after OK Rec still has the
//   typed key in OnQueryClosePage and OnPreReport, after Cancel it has the stored key.
// Measured elsewhere: the same with a field outside the key (open PR 2814, RequestPageChangedRowSave.al).
// Not measured: a key of more than one typed field, New() on the request page, a taken key on a table with its own code.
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
// temporary table without code, one row with a blank key, OnModifyRecord returns true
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
// temporary table without code, one row with a blank key, OnModifyRecord returns false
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
// database table without code, on its only row, OnModifyRecord returns true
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
    procedure RequestPageKey_TempPlain_KeyOnly_OK_Renamed()
    // CLAIM: temporary table without code, one row with a blank key inserted in OnOpenPage: the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempPlain");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];OnQueryClosePage OK rec=[N|] rows=[N|];OnPreReport rec=[N|] rows=[N|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPageKey_TempPlain_KeyOnly_Cancel_Renamed()
    // CLAIM: temporary table without code, one row with a blank key inserted in OnOpenPage: the key set to a new value, then Cancel. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempPlain");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];OnQueryClosePage Cancel rec=[N|] rows=[N|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPageKey_TempPlain_KeyThenField_OK_Renamed()
    // CLAIM: temporary table without code, one row with a blank key inserted in OnOpenPage: the key set to a new value, then another field, then OK. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempPlain");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];field set [N|typed];OnQueryClosePage OK rec=[N|typed] rows=[N|typed];OnPreReport rec=[N|typed] rows=[N|typed]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPageKey_TempPlain_KeyThenField_Cancel_Renamed()
    // CLAIM: temporary table without code, one row with a blank key inserted in OnOpenPage: the key set to a new value, then another field, then Cancel. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempPlain");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];field set [N|typed];OnQueryClosePage Cancel rec=[N|typed] rows=[N|typed]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPageKey_TempPlain_FieldThenKey_OK_Renamed()
    // CLAIM: temporary table without code, one row with a blank key inserted in OnOpenPage: another field set, then the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(false);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempPlain");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];field set [|typed];key set [N|typed];OnQueryClosePage OK rec=[N|typed] rows=[N|typed];OnPreReport rec=[N|typed] rows=[N|typed]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempPlainHandler')]
    procedure RequestPageKey_TempPlain_KeyBack_OK_KeepsKey()
    // CLAIM: temporary table without code, one row with a blank key inserted in OnOpenPage: the key set to a new value and back, then OK. The row keeps its key.
    begin
        Initialize(false);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempPlain");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];key back [|];OnQueryClosePage OK rec=[|] rows=[|];OnPreReport rec=[|] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPageKey_TempModifyTrue_KeyOnly_OK_Renamed()
    // CLAIM: temporary table without code, one row with a blank key, OnModifyRecord returns true: the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];OnQueryClosePage OK rec=[N|] rows=[N|];OnPreReport rec=[N|] rows=[N|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPageKey_TempModifyTrue_KeyOnly_Cancel_Renamed()
    // CLAIM: temporary table without code, one row with a blank key, OnModifyRecord returns true: the key set to a new value, then Cancel. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];OnQueryClosePage Cancel rec=[N|] rows=[N|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPageKey_TempModifyTrue_KeyThenField_OK_Renamed()
    // CLAIM: temporary table without code, one row with a blank key, OnModifyRecord returns true: the key set to a new value, then another field, then OK. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];field set [N|typed];OnQueryClosePage OK rec=[N|typed] rows=[N|typed];OnPreReport rec=[N|typed] rows=[N|typed]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPageKey_TempModifyTrue_KeyThenField_Cancel_Renamed()
    // CLAIM: temporary table without code, one row with a blank key, OnModifyRecord returns true: the key set to a new value, then another field, then Cancel. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];field set [N|typed];OnQueryClosePage Cancel rec=[N|typed] rows=[N|typed]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPageKey_TempModifyTrue_FieldThenKey_OK_Renamed()
    // CLAIM: temporary table without code, one row with a blank key, OnModifyRecord returns true: another field set, then the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];field set [|typed];key set [N|typed];OnQueryClosePage OK rec=[N|typed] rows=[N|typed];OnPreReport rec=[N|typed] rows=[N|typed]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempModifyTrueHandler')]
    procedure RequestPageKey_TempModifyTrue_KeyBack_OK_Modified()
    // CLAIM: temporary table without code, one row with a blank key, OnModifyRecord returns true: the key set to a new value and back, then OK. The row keeps its key and OnModifyRecord runs.
    begin
        Initialize(false);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyTrue");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];key back [|];OnModifyRecord x=[] rec=[|] rows=[|];OnQueryClosePage OK rec=[|] rows=[|];OnPreReport rec=[|] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPageKey_TempModifyFalse_KeyOnly_OK_Renamed()
    // CLAIM: temporary table without code, one row with a blank key, OnModifyRecord returns false: the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];OnQueryClosePage OK rec=[N|] rows=[N|];OnPreReport rec=[N|] rows=[N|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPageKey_TempModifyFalse_KeyOnly_Cancel_Renamed()
    // CLAIM: temporary table without code, one row with a blank key, OnModifyRecord returns false: the key set to a new value, then Cancel. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];OnQueryClosePage Cancel rec=[N|] rows=[N|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPageKey_TempModifyFalse_KeyThenField_OK_Renamed()
    // CLAIM: temporary table without code, one row with a blank key, OnModifyRecord returns false: the key set to a new value, then another field, then OK. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];field set [N|typed];OnQueryClosePage OK rec=[N|typed] rows=[N|typed];OnPreReport rec=[N|typed] rows=[N|typed]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPageKey_TempModifyFalse_KeyThenField_Cancel_Renamed()
    // CLAIM: temporary table without code, one row with a blank key, OnModifyRecord returns false: the key set to a new value, then another field, then Cancel. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];field set [N|typed];OnQueryClosePage Cancel rec=[N|typed] rows=[N|typed]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPageKey_TempModifyFalse_FieldThenKey_OK_Renamed()
    // CLAIM: temporary table without code, one row with a blank key, OnModifyRecord returns false: another field set, then the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];field set [|typed];key set [N|typed];OnQueryClosePage OK rec=[N|typed] rows=[N|typed];OnPreReport rec=[N|typed] rows=[N|typed]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempModifyFalseHandler')]
    procedure RequestPageKey_TempModifyFalse_KeyBack_OK_Modified()
    // CLAIM: temporary table without code, one row with a blank key, OnModifyRecord returns false: the key set to a new value and back, then OK. The row keeps its key and OnModifyRecord runs.
    begin
        Initialize(false);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempModifyFalse");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];key back [|];OnModifyRecord x=[] rec=[|] rows=[|];OnQueryClosePage OK rec=[|] rows=[|];OnPreReport rec=[|] rows=[|]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_KeyOnly_OK_Renamed()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(true);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];OnQueryClosePage OK rec=[N|] rows=[N|][P|second];OnPreReport rec=[N|] rows=[N|][P|second]; stored[A|stored][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_KeyOnly_Cancel_Renamed()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: the key set to a new value, then Cancel. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(true);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];OnQueryClosePage Cancel rec=[N|] rows=[N|][P|second]; stored[A|stored][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_KeyThenField_OK_Renamed()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: the key set to a new value, then another field, then OK. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(true);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];field set [N|typed];OnQueryClosePage OK rec=[N|typed] rows=[N|typed][P|second];OnPreReport rec=[N|typed] rows=[N|typed][P|second]; stored[A|stored][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_KeyThenField_Cancel_Renamed()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: the key set to a new value, then another field, then Cancel. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(true);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];field set [N|typed];OnQueryClosePage Cancel rec=[N|typed] rows=[N|typed][P|second]; stored[A|stored][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_FieldThenKey_OK_Renamed()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: another field set, then the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(true);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];field set [|typed];key set [N|typed];OnQueryClosePage OK rec=[N|typed] rows=[N|typed][P|second];OnPreReport rec=[N|typed] rows=[N|typed][P|second]; stored[A|stored][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_KeyBack_OK_KeepsKey()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: the key set to a new value and back, then OK. The row keeps its key.
    begin
        Initialize(true);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [N|];key back [|];OnQueryClosePage OK rec=[|] rows=[|][P|second];OnPreReport rec=[|] rows=[|][P|second]; stored[A|stored][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_KeyTaken_OK_RecKeepsTypedKey()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: the key set to that of the second row, then OK. No error: the row keeps its key, Rec keeps the typed one.
    begin
        Initialize(true);
        Change := 'KeyTaken';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [P|];OnQueryClosePage OK rec=[P|] rows=[|][P|second];OnPreReport rec=[P|] rows=[|][P|second]; stored[A|stored][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempTwoRowsHandler')]
    procedure RequestPageKey_TempTwoRows_KeyTaken_Cancel_RecBackToStoredKey()
    // CLAIM: temporary table without code, OnOpenPage inserts a second row and goes back to the first one: the key set to that of the second row, then Cancel. No error: the row keeps its key and Rec has it again.
    begin
        Initialize(true);
        Change := 'KeyTaken';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [|];key set [P|];OnQueryClosePage Cancel rec=[|] rows=[|][P|second]; stored[A|stored][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPageKey_TempTableCode_KeyOnly_OK_Renamed()
    // CLAIM: temporary table with triggers that write to a log table: the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs, and the rename triggers of the table run, not its modify triggers.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTableCode");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [0|];key set [9|];OnQueryClosePage OK rec=[9|] rows=[9|];OnPreReport rec=[9|] rows=[9|]; stored[A|stored][1|stored] triggers TABLEONBEFOREINSERT TABLEONAFTERINSERT TABLEONBEFORERENAME TABLEEXTONBEFORERENAME ONRENAME TABLEEXTONRENAME TABLEEXTONAFTERRENAME TABLEONAFTERRENAME');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPageKey_TempTableCode_KeyOnly_Cancel_Renamed()
    // CLAIM: temporary table with triggers that write to a log table: the key set to a new value, then Cancel. The row has the typed key when OnQueryClosePage runs, and the rename triggers of the table run, not its modify triggers.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempTableCode");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [0|];key set [9|];OnQueryClosePage Cancel rec=[9|] rows=[9|]; stored[A|stored][1|stored] triggers TABLEONBEFOREINSERT TABLEONAFTERINSERT TABLEONBEFORERENAME TABLEEXTONBEFORERENAME ONRENAME TABLEEXTONRENAME TABLEEXTONAFTERRENAME TABLEONAFTERRENAME');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPageKey_TempTableCode_KeyThenField_OK_Renamed()
    // CLAIM: temporary table with triggers that write to a log table: the key set to a new value, then another field, then OK. The row has the typed key when OnQueryClosePage runs, and the rename triggers of the table run, not its modify triggers.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTableCode");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [0|];key set [9|];field set [9|typed];OnQueryClosePage OK rec=[9|typed] rows=[9|typed];OnPreReport rec=[9|typed] rows=[9|typed]; stored[A|stored][1|stored] triggers TABLEONBEFOREINSERT TABLEONAFTERINSERT TABLEONBEFOREVALIDATE TABLEEXTONBEFOREVALIDATE ONVALIDATE TABLEEXTONAFTERVALIDATE TABLEONAFTERVALIDATE TABLEONBEFORERENAME TABLEEXTONBEFORERENAME ONRENAME TABLEEXTONRENAME TABLEEXTONAFTERRENAME TABLEONAFTERRENAME');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPageKey_TempTableCode_KeyThenField_Cancel_Renamed()
    // CLAIM: temporary table with triggers that write to a log table: the key set to a new value, then another field, then Cancel. The row has the typed key when OnQueryClosePage runs, and the rename triggers of the table run, not its modify triggers.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK TempTableCode");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [0|];key set [9|];field set [9|typed];OnQueryClosePage Cancel rec=[9|typed] rows=[9|typed]; stored[A|stored][1|stored] triggers TABLEONBEFOREINSERT TABLEONAFTERINSERT TABLEONBEFOREVALIDATE TABLEEXTONBEFOREVALIDATE ONVALIDATE TABLEEXTONAFTERVALIDATE TABLEONAFTERVALIDATE TABLEONBEFORERENAME TABLEEXTONBEFORERENAME ONRENAME TABLEEXTONRENAME TABLEEXTONAFTERRENAME TABLEONAFTERRENAME');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPageKey_TempTableCode_FieldThenKey_OK_Renamed()
    // CLAIM: temporary table with triggers that write to a log table: another field set, then the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs, and the rename triggers of the table run, not its modify triggers.
    begin
        Initialize(false);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTableCode");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [0|];field set [0|typed];key set [9|typed];OnQueryClosePage OK rec=[9|typed] rows=[9|typed];OnPreReport rec=[9|typed] rows=[9|typed]; stored[A|stored][1|stored] triggers TABLEONBEFOREINSERT TABLEONAFTERINSERT TABLEONBEFOREVALIDATE TABLEEXTONBEFOREVALIDATE ONVALIDATE TABLEEXTONAFTERVALIDATE TABLEONAFTERVALIDATE TABLEONBEFORERENAME TABLEEXTONBEFORERENAME ONRENAME TABLEEXTONRENAME TABLEEXTONAFTERRENAME TABLEONAFTERRENAME');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempTableCodeHandler')]
    procedure RequestPageKey_TempTableCode_KeyBack_OK_Modified()
    // CLAIM: temporary table with triggers that write to a log table: the key set to a new value and back, then OK. The row keeps its key and the modify triggers of the table run, not its rename triggers.
    begin
        Initialize(false);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK TempTableCode");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [0|];key set [9|];key back [0|];OnQueryClosePage OK rec=[0|] rows=[0|];OnPreReport rec=[0|] rows=[0|]; stored[A|stored][1|stored] triggers TABLEONBEFOREINSERT TABLEONAFTERINSERT TABLEONBEFOREMODIFY TABLEEXTONBEFOREMODIFY ONMODIFY TABLEEXTONMODIFY TABLEEXTONAFTERMODIFY TABLEONAFTERMODIFY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPageKey_DbPlain_KeyOnly_OK_Renamed()
    // CLAIM: database table without code, on its only row: the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbPlain");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][1|stored] triggers;OnQueryClosePage OK rec=[N|stored] rows=[N|stored];OnPreReport rec=[N|stored] rows=[N|stored]; stored[N|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPageKey_DbPlain_KeyOnly_Cancel_Renamed()
    // CLAIM: database table without code, on its only row: the key set to a new value, then Cancel. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbPlain");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][1|stored] triggers;OnQueryClosePage Cancel rec=[N|stored] rows=[N|stored]; stored[N|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPageKey_DbPlain_KeyThenField_OK_Renamed()
    // CLAIM: database table without code, on its only row: the key set to a new value, then another field, then OK. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbPlain");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][1|stored] triggers;field set [N|typed] stored[A|stored][1|stored] triggers;OnQueryClosePage OK rec=[N|typed] rows=[N|typed];OnPreReport rec=[N|typed] rows=[N|typed]; stored[N|typed][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPageKey_DbPlain_KeyThenField_Cancel_Renamed()
    // CLAIM: database table without code, on its only row: the key set to a new value, then another field, then Cancel. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbPlain");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][1|stored] triggers;field set [N|typed] stored[A|stored][1|stored] triggers;OnQueryClosePage Cancel rec=[N|typed] rows=[N|typed]; stored[N|typed][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPageKey_DbPlain_FieldThenKey_OK_Renamed()
    // CLAIM: database table without code, on its only row: another field set, then the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(false);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbPlain");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];field set [A|typed] stored[A|stored][1|stored] triggers;key set [N|typed] stored[A|stored][1|stored] triggers;OnQueryClosePage OK rec=[N|typed] rows=[N|typed];OnPreReport rec=[N|typed] rows=[N|typed]; stored[N|typed][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbPlainHandler')]
    procedure RequestPageKey_DbPlain_KeyBack_OK_KeepsKey()
    // CLAIM: database table without code, on its only row: the key set to a new value and back, then OK. The row keeps its key.
    begin
        Initialize(false);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbPlain");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][1|stored] triggers;key back [A|stored] stored[A|stored][1|stored] triggers;OnQueryClosePage OK rec=[A|stored] rows=[A|stored];OnPreReport rec=[A|stored] rows=[A|stored]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPageKey_DbModifyTrue_KeyOnly_OK_Renamed()
    // CLAIM: database table without code, on its only row, OnModifyRecord returns true: the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][1|stored] triggers;OnQueryClosePage OK rec=[N|stored] rows=[N|stored];OnPreReport rec=[N|stored] rows=[N|stored]; stored[N|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPageKey_DbModifyTrue_KeyOnly_Cancel_Renamed()
    // CLAIM: database table without code, on its only row, OnModifyRecord returns true: the key set to a new value, then Cancel. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][1|stored] triggers;OnQueryClosePage Cancel rec=[N|stored] rows=[N|stored]; stored[N|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPageKey_DbModifyTrue_KeyThenField_OK_Renamed()
    // CLAIM: database table without code, on its only row, OnModifyRecord returns true: the key set to a new value, then another field, then OK. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][1|stored] triggers;field set [N|typed] stored[A|stored][1|stored] triggers;OnQueryClosePage OK rec=[N|typed] rows=[N|typed];OnPreReport rec=[N|typed] rows=[N|typed]; stored[N|typed][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPageKey_DbModifyTrue_KeyThenField_Cancel_Renamed()
    // CLAIM: database table without code, on its only row, OnModifyRecord returns true: the key set to a new value, then another field, then Cancel. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][1|stored] triggers;field set [N|typed] stored[A|stored][1|stored] triggers;OnQueryClosePage Cancel rec=[N|typed] rows=[N|typed]; stored[N|typed][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPageKey_DbModifyTrue_FieldThenKey_OK_Renamed()
    // CLAIM: database table without code, on its only row, OnModifyRecord returns true: another field set, then the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs, and OnModifyRecord does not run.
    begin
        Initialize(false);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];field set [A|typed] stored[A|stored][1|stored] triggers;key set [N|typed] stored[A|stored][1|stored] triggers;OnQueryClosePage OK rec=[N|typed] rows=[N|typed];OnPreReport rec=[N|typed] rows=[N|typed]; stored[N|typed][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbModifyTrueHandler')]
    procedure RequestPageKey_DbModifyTrue_KeyBack_OK_Modified()
    // CLAIM: database table without code, on its only row, OnModifyRecord returns true: the key set to a new value and back, then OK. The row keeps its key and OnModifyRecord runs.
    begin
        Initialize(false);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbModifyTrue");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][1|stored] triggers;key back [A|stored] stored[A|stored][1|stored] triggers;OnModifyRecord x=[A] rec=[A|stored] rows=[A|stored];OnQueryClosePage OK rec=[A|stored] rows=[A|stored];OnPreReport rec=[A|stored] rows=[A|stored]; stored[A|stored][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_KeyOnly_OK_Renamed()
    // CLAIM: database table without code, with a second row: the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(true);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][P|second][1|stored] triggers;OnQueryClosePage OK rec=[N|stored] rows=[N|stored][P|second];OnPreReport rec=[N|stored] rows=[N|stored][P|second]; stored[N|stored][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_KeyOnly_Cancel_Renamed()
    // CLAIM: database table without code, with a second row: the key set to a new value, then Cancel. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(true);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][P|second][1|stored] triggers;OnQueryClosePage Cancel rec=[N|stored] rows=[N|stored][P|second]; stored[N|stored][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_KeyThenField_OK_Renamed()
    // CLAIM: database table without code, with a second row: the key set to a new value, then another field, then OK. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(true);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][P|second][1|stored] triggers;field set [N|typed] stored[A|stored][P|second][1|stored] triggers;OnQueryClosePage OK rec=[N|typed] rows=[N|typed][P|second];OnPreReport rec=[N|typed] rows=[N|typed][P|second]; stored[N|typed][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_KeyThenField_Cancel_Renamed()
    // CLAIM: database table without code, with a second row: the key set to a new value, then another field, then Cancel. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(true);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][P|second][1|stored] triggers;field set [N|typed] stored[A|stored][P|second][1|stored] triggers;OnQueryClosePage Cancel rec=[N|typed] rows=[N|typed][P|second]; stored[N|typed][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_FieldThenKey_OK_Renamed()
    // CLAIM: database table without code, with a second row: another field set, then the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs.
    begin
        Initialize(true);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];field set [A|typed] stored[A|stored][P|second][1|stored] triggers;key set [N|typed] stored[A|stored][P|second][1|stored] triggers;OnQueryClosePage OK rec=[N|typed] rows=[N|typed][P|second];OnPreReport rec=[N|typed] rows=[N|typed][P|second]; stored[N|typed][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_KeyBack_OK_KeepsKey()
    // CLAIM: database table without code, with a second row: the key set to a new value and back, then OK. The row keeps its key.
    begin
        Initialize(true);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [N|stored] stored[A|stored][P|second][1|stored] triggers;key back [A|stored] stored[A|stored][P|second][1|stored] triggers;OnQueryClosePage OK rec=[A|stored] rows=[A|stored][P|second];OnPreReport rec=[A|stored] rows=[A|stored][P|second]; stored[A|stored][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_KeyTaken_OK_RecKeepsTypedKey()
    // CLAIM: database table without code, with a second row: the key set to that of the second row, then OK. No error: the row keeps its key, Rec keeps the typed one.
    begin
        Initialize(true);
        Change := 'KeyTaken';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [P|stored] stored[A|stored][P|second][1|stored] triggers;OnQueryClosePage OK rec=[P|stored] rows=[A|stored][P|second];OnPreReport rec=[P|stored] rows=[A|stored][P|second]; stored[A|stored][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTwoRowsHandler')]
    procedure RequestPageKey_DbTwoRows_KeyTaken_Cancel_RecBackToStoredKey()
    // CLAIM: database table without code, with a second row: the key set to that of the second row, then Cancel. No error: the row keeps its key and Rec has it again.
    begin
        Initialize(true);
        Change := 'KeyTaken';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbTwoRows");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [A|stored];key set [P|stored] stored[A|stored][P|second][1|stored] triggers;OnQueryClosePage Cancel rec=[A|stored] rows=[A|stored][P|second]; stored[A|stored][P|second][1|stored] triggers');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageKey_DbTableCode_KeyOnly_OK_Renamed()
    // CLAIM: database table with triggers that write to a log table: the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs, and the rename triggers of the table run, not its modify triggers.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTableCode");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [1|stored];key set [9|stored] stored[A|stored][1|stored] triggers;OnQueryClosePage OK rec=[9|stored] rows=[9|stored];OnPreReport rec=[9|stored] rows=[9|stored]; stored[A|stored][9|stored] triggers TABLEONBEFORERENAME TABLEEXTONBEFORERENAME ONRENAME TABLEEXTONRENAME ONGLOBALRENAME ONDATABASERENAME TABLEEXTONAFTERRENAME TABLEONAFTERRENAME');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageKey_DbTableCode_KeyOnly_Cancel_Renamed()
    // CLAIM: database table with triggers that write to a log table: the key set to a new value, then Cancel. The row has the typed key when OnQueryClosePage runs, and the rename triggers of the table run, not its modify triggers.
    begin
        Initialize(false);
        Change := 'KeyOnly';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbTableCode");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [1|stored];key set [9|stored] stored[A|stored][1|stored] triggers;OnQueryClosePage Cancel rec=[9|stored] rows=[9|stored]; stored[A|stored][9|stored] triggers TABLEONBEFORERENAME TABLEEXTONBEFORERENAME ONRENAME TABLEEXTONRENAME ONGLOBALRENAME ONDATABASERENAME TABLEEXTONAFTERRENAME TABLEONAFTERRENAME');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageKey_DbTableCode_KeyThenField_OK_Renamed()
    // CLAIM: database table with triggers that write to a log table: the key set to a new value, then another field, then OK. The row has the typed key when OnQueryClosePage runs, and the rename triggers of the table run, not its modify triggers.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTableCode");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [1|stored];key set [9|stored] stored[A|stored][1|stored] triggers;field set [9|typed] stored[A|stored][1|stored] triggers TABLEONBEFOREVALIDATE TABLEEXTONBEFOREVALIDATE ONVALIDATE TABLEEXTONAFTERVALIDATE TABLEONAFTERVALIDATE;OnQueryClosePage OK rec=[9|typed] rows=[9|typed];OnPreReport rec=[9|typed] rows=[9|typed]; stored[A|stored][9|typed] triggers TABLEONBEFOREVALIDATE TABLEEXTONBEFOREVALIDATE ONVALIDATE TABLEEXTONAFTERVALIDATE TABLEONAFTERVALIDATE TABLEONBEFORERENAME TABLEEXTONBEFORERENAME ONRENAME TABLEEXTONRENAME ONGLOBALRENAME ONDATABASERENAME TABLEEXTONAFTERRENAME TABLEONAFTERRENAME');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageKey_DbTableCode_KeyThenField_Cancel_Renamed()
    // CLAIM: database table with triggers that write to a log table: the key set to a new value, then another field, then Cancel. The row has the typed key when OnQueryClosePage runs, and the rename triggers of the table run, not its modify triggers.
    begin
        Initialize(false);
        Change := 'KeyThenField';
        CloseWith := 'Cancel';
        Report.Run(Report::"RPT RQK DbTableCode");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [1|stored];key set [9|stored] stored[A|stored][1|stored] triggers;field set [9|typed] stored[A|stored][1|stored] triggers TABLEONBEFOREVALIDATE TABLEEXTONBEFOREVALIDATE ONVALIDATE TABLEEXTONAFTERVALIDATE TABLEONAFTERVALIDATE;OnQueryClosePage Cancel rec=[9|typed] rows=[9|typed]; stored[A|stored][9|typed] triggers TABLEONBEFOREVALIDATE TABLEEXTONBEFOREVALIDATE ONVALIDATE TABLEEXTONAFTERVALIDATE TABLEONAFTERVALIDATE TABLEONBEFORERENAME TABLEEXTONBEFORERENAME ONRENAME TABLEEXTONRENAME ONGLOBALRENAME ONDATABASERENAME TABLEEXTONAFTERRENAME TABLEONAFTERRENAME');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageKey_DbTableCode_FieldThenKey_OK_Renamed()
    // CLAIM: database table with triggers that write to a log table: another field set, then the key set to a new value, then OK. The row has the typed key when OnQueryClosePage runs, and the rename triggers of the table run, not its modify triggers.
    begin
        Initialize(false);
        Change := 'FieldThenKey';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTableCode");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [1|stored];field set [1|typed] stored[A|stored][1|stored] triggers TABLEONBEFOREVALIDATE TABLEEXTONBEFOREVALIDATE ONVALIDATE TABLEEXTONAFTERVALIDATE TABLEONAFTERVALIDATE;key set [9|typed] stored[A|stored][1|stored] triggers TABLEONBEFOREVALIDATE TABLEEXTONBEFOREVALIDATE ONVALIDATE TABLEEXTONAFTERVALIDATE TABLEONAFTERVALIDATE;OnQueryClosePage OK rec=[9|typed] rows=[9|typed];OnPreReport rec=[9|typed] rows=[9|typed]; stored[A|stored][9|typed] triggers TABLEONBEFOREVALIDATE TABLEEXTONBEFOREVALIDATE ONVALIDATE TABLEEXTONAFTERVALIDATE TABLEONAFTERVALIDATE TABLEONBEFORERENAME TABLEEXTONBEFORERENAME ONRENAME TABLEEXTONRENAME ONGLOBALRENAME ONDATABASERENAME TABLEEXTONAFTERRENAME TABLEONAFTERRENAME');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DbTableCodeHandler')]
    procedure RequestPageKey_DbTableCode_KeyBack_OK_Modified()
    // CLAIM: database table with triggers that write to a log table: the key set to a new value and back, then OK. The row keeps its key and the modify triggers of the table run, not its rename triggers.
    begin
        Initialize(false);
        Change := 'KeyBack';
        CloseWith := 'OK';
        Report.Run(Report::"RPT RQK DbTableCode");
        Observer.Observe('result', Result());
        Observer.Expect('result', 'opened [1|stored];key set [9|stored] stored[A|stored][1|stored] triggers;key back [1|stored] stored[A|stored][1|stored] triggers;OnQueryClosePage OK rec=[1|stored] rows=[1|stored];OnPreReport rec=[1|stored] rows=[1|stored]; stored[A|stored][1|stored] triggers TABLEONBEFOREMODIFY TABLEEXTONBEFOREMODIFY ONMODIFY TABLEEXTONMODIFY ONGLOBALMODIFY ONDATABASEMODIFY TABLEEXTONAFTERMODIFY TABLEONAFTERMODIFY');
        Observer.Verify();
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
