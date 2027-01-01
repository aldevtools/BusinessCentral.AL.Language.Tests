// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-request-page
// Scope: in-scope
// Fixtures used: ALTFixtureCleanup, Probe Observer (69160), SH Trace (53001), LT Y Line (75530), ALT Color (60010); own reports 95812 to 95814
// Probe (al-runner issues 6924 and 11500): a request page WITH a source table that also has controls over variables of its own requestpage section,
//   and whose OnQueryClosePage leaves with a plain exit; or runs to its end.
// Area: 14 value types by source table (temporary, database) by close (the handler invokes OK, Cancel, or returns): Value() at the open, SetValue,
//   OnValidate, Value() after it, the variable in OnQueryClosePage and OnClosePage. Then the request page of a partner suite with a Boolean
//   variable: what the handler does (reads a field, reads or sets the variable, sets a field) by close, RunModal of a report variable, and
//   Report.Run, Report.RunModal and Report.RunRequestPage.
// Results: measured on 27.5, 28.5 and 29.0, the same on all three. OK runs the report (RunRequestPage: returns the options); Cancel and a page the handler
//   leaves open do not. OnQueryClosePage and OnClosePage run in all three cases and read the variable with its last value. In the type cells the
//   database source table gives the same trace as the temporary one.
// Measured elsewhere: the 14 types without a source table (open PR 3134); a page left open with a source table and exit(true) or exit(false)
//   (RequestPageLeftOpenSourceTable.al); the forms of exit without a section variable (open PR 3186); a changed row at OK (open PRs 2814, 2863).
// Not measured: a request page of a report extension or an XmlPort, parts, SaveValues, OnAssistEdit.
// BC versions: 27.5, 28.5, 29.0

// local object: the request page, its source table and the variables of its section are what is measured
report 95812 "RPT RSV Types Temp"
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
                field(TextCtl; TextVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(CodeCtl; CodeVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(IntegerCtl; IntegerVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(BigIntegerCtl; BigIntegerVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(DecimalCtl; DecimalVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(BooleanCtl; BooleanVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(DateCtl; DateVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(TimeCtl; TimeVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(DateTimeCtl; DateTimeVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(DurationCtl; DurationVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(GuidCtl; GuidVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(DateFormulaCtl; DateFormulaVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(OptionCtl; OptionVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(EnumCtl; EnumVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
            }
        }

        var
            TextVar: Text;
            CodeVar: Code[20];
            IntegerVar: Integer;
            BigIntegerVar: BigInteger;
            DecimalVar: Decimal;
            BooleanVar: Boolean;
            DateVar: Date;
            TimeVar: Time;
            DateTimeVar: DateTime;
            DurationVar: Duration;
            GuidVar: Guid;
            DateFormulaVar: DateFormula;
            OptionVar: Option Alpha,Beta,Gamma;
            EnumVar: Enum "ALT Color";

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.DocNo := 'A';
            Rec.Insert();
            TextVar := 'Pre';
            CodeVar := 'PRE';
            IntegerVar := 7;
            BigIntegerVar := 7;
            DecimalVar := 7.5;
            BooleanVar := true;
            DateVar := 20260102D;
            TimeVar := 020000T;
            DateTimeVar := CreateDateTime(20260102D, 020000T);
            DurationVar := 3600000;
            GuidVar := '{11111111-2222-3333-4444-555555555555}';
            Evaluate(DateFormulaVar, '<1W>');
            OptionVar := OptionVar::Gamma;
            EnumVar := EnumVar::Blue;
            Log.Add('OnOpenPage ' + Shown());
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            if CloseAction <> CloseAction::OK then
                exit;
        end;

        trigger OnClosePage()
        begin
            Log.Add('OnClosePage ' + Shown());
        end;

        local procedure Shown(): Text
        begin
            case Which of
                1:
                    exit(Format(TextVar, 0, 9));
                2:
                    exit(Format(CodeVar, 0, 9));
                3:
                    exit(Format(IntegerVar, 0, 9));
                4:
                    exit(Format(BigIntegerVar, 0, 9));
                5:
                    exit(Format(DecimalVar, 0, 9));
                6:
                    exit(Format(BooleanVar, 0, 9));
                7:
                    exit(Format(DateVar, 0, 9));
                8:
                    exit(Format(TimeVar, 0, 9));
                9:
                    exit(Format(DateTimeVar, 0, 9));
                10:
                    exit(Format(DurationVar, 0, 9));
                11:
                    exit(Format(GuidVar, 0, 9));
                12:
                    exit(Format(DateFormulaVar, 0, 9));
                13:
                    exit(Format(OptionVar, 0, 9));
                14:
                    exit(Format(EnumVar, 0, 9));
            end;
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('OnPreReport');
    end;

    var
        Log: Codeunit "SH Trace";
        Which: Integer;

    procedure SetWhich(NewWhich: Integer)
    begin
        Which := NewWhich;
    end;
}

// local object: the request page, its source table and the variables of its section are what is measured
report 95813 "RPT RSV Types Database"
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
                field(TextCtl; TextVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(CodeCtl; CodeVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(IntegerCtl; IntegerVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(BigIntegerCtl; BigIntegerVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(DecimalCtl; DecimalVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(BooleanCtl; BooleanVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(DateCtl; DateVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(TimeCtl; TimeVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(DateTimeCtl; DateTimeVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(DurationCtl; DurationVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(GuidCtl; GuidVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(DateFormulaCtl; DateFormulaVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(OptionCtl; OptionVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
                field(EnumCtl; EnumVar)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('OnValidate ' + Shown());
                    end;
                }
            }
        }

        var
            TextVar: Text;
            CodeVar: Code[20];
            IntegerVar: Integer;
            BigIntegerVar: BigInteger;
            DecimalVar: Decimal;
            BooleanVar: Boolean;
            DateVar: Date;
            TimeVar: Time;
            DateTimeVar: DateTime;
            DurationVar: Duration;
            GuidVar: Guid;
            DateFormulaVar: DateFormula;
            OptionVar: Option Alpha,Beta,Gamma;
            EnumVar: Enum "ALT Color";

        trigger OnOpenPage()
        begin
            Rec.FindFirst();
            TextVar := 'Pre';
            CodeVar := 'PRE';
            IntegerVar := 7;
            BigIntegerVar := 7;
            DecimalVar := 7.5;
            BooleanVar := true;
            DateVar := 20260102D;
            TimeVar := 020000T;
            DateTimeVar := CreateDateTime(20260102D, 020000T);
            DurationVar := 3600000;
            GuidVar := '{11111111-2222-3333-4444-555555555555}';
            Evaluate(DateFormulaVar, '<1W>');
            OptionVar := OptionVar::Gamma;
            EnumVar := EnumVar::Blue;
            Log.Add('OnOpenPage ' + Shown());
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            if CloseAction <> CloseAction::OK then
                exit;
        end;

        trigger OnClosePage()
        begin
            Log.Add('OnClosePage ' + Shown());
        end;

        local procedure Shown(): Text
        begin
            case Which of
                1:
                    exit(Format(TextVar, 0, 9));
                2:
                    exit(Format(CodeVar, 0, 9));
                3:
                    exit(Format(IntegerVar, 0, 9));
                4:
                    exit(Format(BigIntegerVar, 0, 9));
                5:
                    exit(Format(DecimalVar, 0, 9));
                6:
                    exit(Format(BooleanVar, 0, 9));
                7:
                    exit(Format(DateVar, 0, 9));
                8:
                    exit(Format(TimeVar, 0, 9));
                9:
                    exit(Format(DateTimeVar, 0, 9));
                10:
                    exit(Format(DurationVar, 0, 9));
                11:
                    exit(Format(GuidVar, 0, 9));
                12:
                    exit(Format(DateFormulaVar, 0, 9));
                13:
                    exit(Format(OptionVar, 0, 9));
                14:
                    exit(Format(EnumVar, 0, 9));
            end;
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('OnPreReport');
    end;

    var
        Log: Codeunit "SH Trace";
        Which: Integer;

    procedure SetWhich(NewWhich: Integer)
    begin
        Which := NewWhich;
    end;
}

// local object: the request page, its source table and the variable of its section are what is measured
// The page of the partner suite: a temporary row that OnOpenPage fills from a global of the report, three controls over fields of Rec, one over a
// Boolean of the requestpage section, and an OnQueryClosePage that sets no return value anywhere.
report 95814 "RPT RSV Import"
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
                group(Import)
                {
                    field(KeyCtl; Rec.DocNo) { ApplicationArea = All; }
                    field(TextCtl; Rec.Descr) { ApplicationArea = All; }
                    field(AmountCtl; Rec.Amount) { ApplicationArea = All; }
                    field(LaterCtl; Later) { ApplicationArea = All; }
                }
            }
        }

        var
            Later: Boolean;

        trigger OnOpenPage()
        begin
            Rec.Init();
            Rec.DocNo := StartKey;
            if Rec.DocNo = '' then
                Rec.DocNo := 'D1'; // Report.Run, RunModal and RunRequestPage cannot pass a key
            Rec.Insert();
            Later := true;
            Log.Add('OnOpenPage');
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.Add('OnQueryClosePage ' + Format(CloseAction) + ' ' + Shown());
            if CloseAction <> CloseAction::OK then
                exit;
            Confirmed := true;

            if not Later then
                exit;
            Log.Add('later');
        end;

        trigger OnClosePage()
        begin
            Log.Add('OnClosePage ' + Shown());
        end;

        local procedure Shown(): Text
        begin
            exit('[' + Rec.DocNo + '|' + Rec.Descr + '|' + Format(Later, 0, 9) + ']');
        end;
    }

    trigger OnPreReport()
    begin
        Log.Add('OnPreReport');
    end;

    var
        Log: Codeunit "SH Trace";
        Confirmed: Boolean;
        StartKey: Code[10];

    procedure SetStartKey(NewKey: Code[10])
    begin
        StartKey := NewKey;
    end;

    procedure IsConfirmed(): Boolean
    begin
        exit(Confirmed);
    end;
}

codeunit 95815 "RPT RSV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        Button: Text;
        Change: Text;
        Which: Integer;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Text_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Text variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 1;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage Pre;shown A Pre;OnValidate Abc;shown A Abc;returned;OnQueryClosePage Cancel Abc;OnClosePage Abc;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Text_OK_ReportRuns()
    // CLAIM: request page with a temporary source table and a control over a Text variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('OK', 'Set');
        Which := 1;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage Pre;shown A Pre;OnValidate Abc;shown A Abc;OnQueryClosePage OK Abc;OnClosePage Abc;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Text_Cancel_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Text variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('Cancel', 'Set');
        Which := 1;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage Pre;shown A Pre;OnValidate Abc;shown A Abc;OnQueryClosePage Cancel Abc;OnClosePage Abc;returned;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Code_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Code variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 2;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage PRE;shown A PRE;OnValidate ABC;shown A ABC;returned;OnQueryClosePage Cancel ABC;OnClosePage ABC;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Code_OK_ReportRuns()
    // CLAIM: request page with a temporary source table and a control over a Code variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('OK', 'Set');
        Which := 2;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage PRE;shown A PRE;OnValidate ABC;shown A ABC;OnQueryClosePage OK ABC;OnClosePage ABC;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Code_Cancel_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Code variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('Cancel', 'Set');
        Which := 2;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage PRE;shown A PRE;OnValidate ABC;shown A ABC;OnQueryClosePage Cancel ABC;OnClosePage ABC;returned;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Integer_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Integer variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 3;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7;shown A 7;OnValidate 5;shown A 5;returned;OnQueryClosePage Cancel 5;OnClosePage 5;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Integer_OK_ReportRuns()
    // CLAIM: request page with a temporary source table and a control over a Integer variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('OK', 'Set');
        Which := 3;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7;shown A 7;OnValidate 5;shown A 5;OnQueryClosePage OK 5;OnClosePage 5;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Integer_Cancel_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Integer variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('Cancel', 'Set');
        Which := 3;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7;shown A 7;OnValidate 5;shown A 5;OnQueryClosePage Cancel 5;OnClosePage 5;returned;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_BigInteger_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a BigInteger variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 4;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7;shown A 7;OnValidate 5000000000;shown A 5000000000;returned;OnQueryClosePage Cancel 5000000000;OnClosePage 5000000000;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_BigInteger_OK_ReportRuns()
    // CLAIM: request page with a temporary source table and a control over a BigInteger variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('OK', 'Set');
        Which := 4;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7;shown A 7;OnValidate 5000000000;shown A 5000000000;OnQueryClosePage OK 5000000000;OnClosePage 5000000000;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_BigInteger_Cancel_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a BigInteger variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('Cancel', 'Set');
        Which := 4;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7;shown A 7;OnValidate 5000000000;shown A 5000000000;OnQueryClosePage Cancel 5000000000;OnClosePage 5000000000;returned;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Decimal_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Decimal variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 5;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7.5;shown A 7.50;OnValidate 1234.5;shown A 1,234.50;returned;OnQueryClosePage Cancel 1234.5;OnClosePage 1234.5;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Decimal_OK_ReportRuns()
    // CLAIM: request page with a temporary source table and a control over a Decimal variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('OK', 'Set');
        Which := 5;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7.5;shown A 7.50;OnValidate 1234.5;shown A 1,234.50;OnQueryClosePage OK 1234.5;OnClosePage 1234.5;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Decimal_Cancel_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Decimal variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('Cancel', 'Set');
        Which := 5;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7.5;shown A 7.50;OnValidate 1234.5;shown A 1,234.50;OnQueryClosePage Cancel 1234.5;OnClosePage 1234.5;returned;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Boolean_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Boolean variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 6;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage true;shown A Yes;OnValidate false;shown A No;returned;OnQueryClosePage Cancel false;OnClosePage false;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Boolean_OK_ReportRuns()
    // CLAIM: request page with a temporary source table and a control over a Boolean variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('OK', 'Set');
        Which := 6;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage true;shown A Yes;OnValidate false;shown A No;OnQueryClosePage OK false;OnClosePage false;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Boolean_Cancel_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Boolean variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('Cancel', 'Set');
        Which := 6;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage true;shown A Yes;OnValidate false;shown A No;OnQueryClosePage Cancel false;OnClosePage false;returned;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Date_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Date variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 7;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2026-01-02;shown A 1/2/2026;OnValidate 2026-03-15;shown A 3/15/2026;returned;OnQueryClosePage Cancel 2026-03-15;OnClosePage 2026-03-15;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Date_OK_ReportRuns()
    // CLAIM: request page with a temporary source table and a control over a Date variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('OK', 'Set');
        Which := 7;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2026-01-02;shown A 1/2/2026;OnValidate 2026-03-15;shown A 3/15/2026;OnQueryClosePage OK 2026-03-15;OnClosePage 2026-03-15;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Date_Cancel_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Date variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('Cancel', 'Set');
        Which := 7;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2026-01-02;shown A 1/2/2026;OnValidate 2026-03-15;shown A 3/15/2026;OnQueryClosePage Cancel 2026-03-15;OnClosePage 2026-03-15;returned;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Time_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Time variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 8;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 02:00:00;shown A 2:00:00 AM;OnValidate 10:15:00;shown A 10:15:00 AM;returned;OnQueryClosePage Cancel 10:15:00;OnClosePage 10:15:00;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Time_OK_ReportRuns()
    // CLAIM: request page with a temporary source table and a control over a Time variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('OK', 'Set');
        Which := 8;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 02:00:00;shown A 2:00:00 AM;OnValidate 10:15:00;shown A 10:15:00 AM;OnQueryClosePage OK 10:15:00;OnClosePage 10:15:00;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Time_Cancel_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Time variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('Cancel', 'Set');
        Which := 8;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 02:00:00;shown A 2:00:00 AM;OnValidate 10:15:00;shown A 10:15:00 AM;OnQueryClosePage Cancel 10:15:00;OnClosePage 10:15:00;returned;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_DateTime_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a DateTime variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 9;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2026-01-02T02:00:00Z;shown A 1/2/2026 2:00 AM;OnValidate 2026-03-15T10:15:00Z;shown A 3/15/2026 10:15 AM;returned;OnQueryClosePage Cancel 2026-03-15T10:15:00Z;OnClosePage 2026-03-15T10:15:00Z;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_DateTime_OK_ReportRuns()
    // CLAIM: request page with a temporary source table and a control over a DateTime variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('OK', 'Set');
        Which := 9;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2026-01-02T02:00:00Z;shown A 1/2/2026 2:00 AM;OnValidate 2026-03-15T10:15:00Z;shown A 3/15/2026 10:15 AM;OnQueryClosePage OK 2026-03-15T10:15:00Z;OnClosePage 2026-03-15T10:15:00Z;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_DateTime_Cancel_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a DateTime variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('Cancel', 'Set');
        Which := 9;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2026-01-02T02:00:00Z;shown A 1/2/2026 2:00 AM;OnValidate 2026-03-15T10:15:00Z;shown A 3/15/2026 10:15 AM;OnQueryClosePage Cancel 2026-03-15T10:15:00Z;OnClosePage 2026-03-15T10:15:00Z;returned;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Duration_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Duration variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 10;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage P0DT1H0M0.0S;shown A 1 hour;OnValidate P0DT0H1M30.0S;shown A 1 minute 30 seconds;returned;OnQueryClosePage Cancel P0DT0H1M30.0S;OnClosePage P0DT0H1M30.0S;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Duration_OK_ReportRuns()
    // CLAIM: request page with a temporary source table and a control over a Duration variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('OK', 'Set');
        Which := 10;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage P0DT1H0M0.0S;shown A 1 hour;OnValidate P0DT0H1M30.0S;shown A 1 minute 30 seconds;OnQueryClosePage OK P0DT0H1M30.0S;OnClosePage P0DT0H1M30.0S;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Duration_Cancel_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Duration variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('Cancel', 'Set');
        Which := 10;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage P0DT1H0M0.0S;shown A 1 hour;OnValidate P0DT0H1M30.0S;shown A 1 minute 30 seconds;OnQueryClosePage Cancel P0DT0H1M30.0S;OnClosePage P0DT0H1M30.0S;returned;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Guid_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Guid variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 11;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage {11111111-2222-3333-4444-555555555555};shown A {11111111-2222-3333-4444-555555555555};OnValidate {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};shown A {aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee};returned;OnQueryClosePage Cancel {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};OnClosePage {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Guid_OK_ReportRuns()
    // CLAIM: request page with a temporary source table and a control over a Guid variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('OK', 'Set');
        Which := 11;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage {11111111-2222-3333-4444-555555555555};shown A {11111111-2222-3333-4444-555555555555};OnValidate {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};shown A {aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee};OnQueryClosePage OK {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};OnClosePage {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Guid_Cancel_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Guid variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('Cancel', 'Set');
        Which := 11;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage {11111111-2222-3333-4444-555555555555};shown A {11111111-2222-3333-4444-555555555555};OnValidate {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};shown A {aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee};OnQueryClosePage Cancel {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};OnClosePage {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};returned;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_DateFormula_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a DateFormula variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 12;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 1W;shown A 1W;OnValidate 1M+2D;shown A 1M+2D;returned;OnQueryClosePage Cancel 1M+2D;OnClosePage 1M+2D;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_DateFormula_OK_ReportRuns()
    // CLAIM: request page with a temporary source table and a control over a DateFormula variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('OK', 'Set');
        Which := 12;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 1W;shown A 1W;OnValidate 1M+2D;shown A 1M+2D;OnQueryClosePage OK 1M+2D;OnClosePage 1M+2D;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_DateFormula_Cancel_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a DateFormula variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('Cancel', 'Set');
        Which := 12;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 1W;shown A 1W;OnValidate 1M+2D;shown A 1M+2D;OnQueryClosePage Cancel 1M+2D;OnClosePage 1M+2D;returned;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Option_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Option variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 13;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2;shown A Gamma;OnValidate 1;shown A Beta;returned;OnQueryClosePage Cancel 1;OnClosePage 1;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Option_OK_ReportRuns()
    // CLAIM: request page with a temporary source table and a control over a Option variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('OK', 'Set');
        Which := 13;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2;shown A Gamma;OnValidate 1;shown A Beta;OnQueryClosePage OK 1;OnClosePage 1;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Option_Cancel_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Option variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('Cancel', 'Set');
        Which := 13;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2;shown A Gamma;OnValidate 1;shown A Beta;OnQueryClosePage Cancel 1;OnClosePage 1;returned;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Enum_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Enum variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 14;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 3;shown A Blue;OnValidate 1;shown A Red;returned;OnQueryClosePage Cancel 1;OnClosePage 1;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Enum_OK_ReportRuns()
    // CLAIM: request page with a temporary source table and a control over a Enum variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('OK', 'Set');
        Which := 14;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 3;shown A Blue;OnValidate 1;shown A Red;OnQueryClosePage OK 1;OnClosePage 1;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('TempHandler')]
    procedure RequestPageSectionVariable_Temp_Enum_Cancel_ReportNotRun()
    // CLAIM: request page with a temporary source table and a control over a Enum variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Temp";
    begin
        Initialize('Cancel', 'Set');
        Which := 14;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 3;shown A Blue;OnValidate 1;shown A Red;OnQueryClosePage Cancel 1;OnClosePage 1;returned;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Text_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Text variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 1;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage Pre;shown A Pre;OnValidate Abc;shown A Abc;returned;OnQueryClosePage Cancel Abc;OnClosePage Abc;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Text_OK_ReportRuns()
    // CLAIM: request page with a database source table and a control over a Text variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('OK', 'Set');
        Which := 1;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage Pre;shown A Pre;OnValidate Abc;shown A Abc;OnQueryClosePage OK Abc;OnClosePage Abc;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Text_Cancel_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Text variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('Cancel', 'Set');
        Which := 1;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage Pre;shown A Pre;OnValidate Abc;shown A Abc;OnQueryClosePage Cancel Abc;OnClosePage Abc;returned;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Code_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Code variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 2;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage PRE;shown A PRE;OnValidate ABC;shown A ABC;returned;OnQueryClosePage Cancel ABC;OnClosePage ABC;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Code_OK_ReportRuns()
    // CLAIM: request page with a database source table and a control over a Code variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('OK', 'Set');
        Which := 2;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage PRE;shown A PRE;OnValidate ABC;shown A ABC;OnQueryClosePage OK ABC;OnClosePage ABC;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Code_Cancel_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Code variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('Cancel', 'Set');
        Which := 2;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage PRE;shown A PRE;OnValidate ABC;shown A ABC;OnQueryClosePage Cancel ABC;OnClosePage ABC;returned;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Integer_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Integer variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 3;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7;shown A 7;OnValidate 5;shown A 5;returned;OnQueryClosePage Cancel 5;OnClosePage 5;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Integer_OK_ReportRuns()
    // CLAIM: request page with a database source table and a control over a Integer variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('OK', 'Set');
        Which := 3;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7;shown A 7;OnValidate 5;shown A 5;OnQueryClosePage OK 5;OnClosePage 5;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Integer_Cancel_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Integer variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('Cancel', 'Set');
        Which := 3;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7;shown A 7;OnValidate 5;shown A 5;OnQueryClosePage Cancel 5;OnClosePage 5;returned;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_BigInteger_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a BigInteger variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 4;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7;shown A 7;OnValidate 5000000000;shown A 5000000000;returned;OnQueryClosePage Cancel 5000000000;OnClosePage 5000000000;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_BigInteger_OK_ReportRuns()
    // CLAIM: request page with a database source table and a control over a BigInteger variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('OK', 'Set');
        Which := 4;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7;shown A 7;OnValidate 5000000000;shown A 5000000000;OnQueryClosePage OK 5000000000;OnClosePage 5000000000;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_BigInteger_Cancel_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a BigInteger variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('Cancel', 'Set');
        Which := 4;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7;shown A 7;OnValidate 5000000000;shown A 5000000000;OnQueryClosePage Cancel 5000000000;OnClosePage 5000000000;returned;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Decimal_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Decimal variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 5;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7.5;shown A 7.50;OnValidate 1234.5;shown A 1,234.50;returned;OnQueryClosePage Cancel 1234.5;OnClosePage 1234.5;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Decimal_OK_ReportRuns()
    // CLAIM: request page with a database source table and a control over a Decimal variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('OK', 'Set');
        Which := 5;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7.5;shown A 7.50;OnValidate 1234.5;shown A 1,234.50;OnQueryClosePage OK 1234.5;OnClosePage 1234.5;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Decimal_Cancel_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Decimal variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('Cancel', 'Set');
        Which := 5;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 7.5;shown A 7.50;OnValidate 1234.5;shown A 1,234.50;OnQueryClosePage Cancel 1234.5;OnClosePage 1234.5;returned;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Boolean_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Boolean variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 6;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage true;shown A Yes;OnValidate false;shown A No;returned;OnQueryClosePage Cancel false;OnClosePage false;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Boolean_OK_ReportRuns()
    // CLAIM: request page with a database source table and a control over a Boolean variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('OK', 'Set');
        Which := 6;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage true;shown A Yes;OnValidate false;shown A No;OnQueryClosePage OK false;OnClosePage false;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Boolean_Cancel_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Boolean variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('Cancel', 'Set');
        Which := 6;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage true;shown A Yes;OnValidate false;shown A No;OnQueryClosePage Cancel false;OnClosePage false;returned;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Date_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Date variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 7;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2026-01-02;shown A 1/2/2026;OnValidate 2026-03-15;shown A 3/15/2026;returned;OnQueryClosePage Cancel 2026-03-15;OnClosePage 2026-03-15;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Date_OK_ReportRuns()
    // CLAIM: request page with a database source table and a control over a Date variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('OK', 'Set');
        Which := 7;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2026-01-02;shown A 1/2/2026;OnValidate 2026-03-15;shown A 3/15/2026;OnQueryClosePage OK 2026-03-15;OnClosePage 2026-03-15;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Date_Cancel_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Date variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('Cancel', 'Set');
        Which := 7;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2026-01-02;shown A 1/2/2026;OnValidate 2026-03-15;shown A 3/15/2026;OnQueryClosePage Cancel 2026-03-15;OnClosePage 2026-03-15;returned;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Time_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Time variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 8;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 02:00:00;shown A 2:00:00 AM;OnValidate 10:15:00;shown A 10:15:00 AM;returned;OnQueryClosePage Cancel 10:15:00;OnClosePage 10:15:00;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Time_OK_ReportRuns()
    // CLAIM: request page with a database source table and a control over a Time variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('OK', 'Set');
        Which := 8;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 02:00:00;shown A 2:00:00 AM;OnValidate 10:15:00;shown A 10:15:00 AM;OnQueryClosePage OK 10:15:00;OnClosePage 10:15:00;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Time_Cancel_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Time variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('Cancel', 'Set');
        Which := 8;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 02:00:00;shown A 2:00:00 AM;OnValidate 10:15:00;shown A 10:15:00 AM;OnQueryClosePage Cancel 10:15:00;OnClosePage 10:15:00;returned;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_DateTime_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a DateTime variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 9;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2026-01-02T02:00:00Z;shown A 1/2/2026 2:00 AM;OnValidate 2026-03-15T10:15:00Z;shown A 3/15/2026 10:15 AM;returned;OnQueryClosePage Cancel 2026-03-15T10:15:00Z;OnClosePage 2026-03-15T10:15:00Z;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_DateTime_OK_ReportRuns()
    // CLAIM: request page with a database source table and a control over a DateTime variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('OK', 'Set');
        Which := 9;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2026-01-02T02:00:00Z;shown A 1/2/2026 2:00 AM;OnValidate 2026-03-15T10:15:00Z;shown A 3/15/2026 10:15 AM;OnQueryClosePage OK 2026-03-15T10:15:00Z;OnClosePage 2026-03-15T10:15:00Z;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_DateTime_Cancel_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a DateTime variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('Cancel', 'Set');
        Which := 9;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2026-01-02T02:00:00Z;shown A 1/2/2026 2:00 AM;OnValidate 2026-03-15T10:15:00Z;shown A 3/15/2026 10:15 AM;OnQueryClosePage Cancel 2026-03-15T10:15:00Z;OnClosePage 2026-03-15T10:15:00Z;returned;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Duration_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Duration variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 10;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage P0DT1H0M0.0S;shown A 1 hour;OnValidate P0DT0H1M30.0S;shown A 1 minute 30 seconds;returned;OnQueryClosePage Cancel P0DT0H1M30.0S;OnClosePage P0DT0H1M30.0S;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Duration_OK_ReportRuns()
    // CLAIM: request page with a database source table and a control over a Duration variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('OK', 'Set');
        Which := 10;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage P0DT1H0M0.0S;shown A 1 hour;OnValidate P0DT0H1M30.0S;shown A 1 minute 30 seconds;OnQueryClosePage OK P0DT0H1M30.0S;OnClosePage P0DT0H1M30.0S;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Duration_Cancel_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Duration variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('Cancel', 'Set');
        Which := 10;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage P0DT1H0M0.0S;shown A 1 hour;OnValidate P0DT0H1M30.0S;shown A 1 minute 30 seconds;OnQueryClosePage Cancel P0DT0H1M30.0S;OnClosePage P0DT0H1M30.0S;returned;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Guid_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Guid variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 11;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage {11111111-2222-3333-4444-555555555555};shown A {11111111-2222-3333-4444-555555555555};OnValidate {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};shown A {aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee};returned;OnQueryClosePage Cancel {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};OnClosePage {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Guid_OK_ReportRuns()
    // CLAIM: request page with a database source table and a control over a Guid variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('OK', 'Set');
        Which := 11;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage {11111111-2222-3333-4444-555555555555};shown A {11111111-2222-3333-4444-555555555555};OnValidate {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};shown A {aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee};OnQueryClosePage OK {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};OnClosePage {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Guid_Cancel_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Guid variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('Cancel', 'Set');
        Which := 11;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage {11111111-2222-3333-4444-555555555555};shown A {11111111-2222-3333-4444-555555555555};OnValidate {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};shown A {aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee};OnQueryClosePage Cancel {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};OnClosePage {AAAAAAAA-BBBB-CCCC-DDDD-EEEEEEEEEEEE};returned;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_DateFormula_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a DateFormula variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 12;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 1W;shown A 1W;OnValidate 1M+2D;shown A 1M+2D;returned;OnQueryClosePage Cancel 1M+2D;OnClosePage 1M+2D;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_DateFormula_OK_ReportRuns()
    // CLAIM: request page with a database source table and a control over a DateFormula variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('OK', 'Set');
        Which := 12;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 1W;shown A 1W;OnValidate 1M+2D;shown A 1M+2D;OnQueryClosePage OK 1M+2D;OnClosePage 1M+2D;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_DateFormula_Cancel_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a DateFormula variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('Cancel', 'Set');
        Which := 12;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 1W;shown A 1W;OnValidate 1M+2D;shown A 1M+2D;OnQueryClosePage Cancel 1M+2D;OnClosePage 1M+2D;returned;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Option_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Option variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 13;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2;shown A Gamma;OnValidate 1;shown A Beta;returned;OnQueryClosePage Cancel 1;OnClosePage 1;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Option_OK_ReportRuns()
    // CLAIM: request page with a database source table and a control over a Option variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('OK', 'Set');
        Which := 13;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2;shown A Gamma;OnValidate 1;shown A Beta;OnQueryClosePage OK 1;OnClosePage 1;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Option_Cancel_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Option variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('Cancel', 'Set');
        Which := 13;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 2;shown A Gamma;OnValidate 1;shown A Beta;OnQueryClosePage Cancel 1;OnClosePage 1;returned;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Enum_LeaveOpen_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Enum variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler returns without OK or Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('LeaveOpen', 'Set');
        Which := 14;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 3;shown A Blue;OnValidate 1;shown A Red;returned;OnQueryClosePage Cancel 1;OnClosePage 1;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Enum_OK_ReportRuns()
    // CLAIM: request page with a database source table and a control over a Enum variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes OK and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report runs.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('OK', 'Set');
        Which := 14;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 3;shown A Blue;OnValidate 1;shown A Red;OnQueryClosePage OK 1;OnClosePage 1;returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('DatabaseHandler')]
    procedure RequestPageSectionVariable_Database_Enum_Cancel_ReportNotRun()
    // CLAIM: request page with a database source table and a control over a Enum variable of the requestpage section: Value() shows the value OnOpenPage gave it, SetValue runs OnValidate and changes the variable; the handler invokes Cancel and OnQueryClosePage sets no return value (exit; unless the action is OK): the page closes, OnClosePage runs and the report does not run.
    var
        Types: Report "RPT RSV Types Database";
    begin
        Initialize('Cancel', 'Set');
        Which := 14;
        Types.SetWhich(Which);
        Types.RunModal();
        VerifyResult('OnOpenPage 3;shown A Blue;OnValidate 1;shown A Red;OnQueryClosePage Cancel 1;OnClosePage 1;returned;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Read_LeaveOpen_VarRunModal_ReportNotRun()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads one field, then the handler returns without OK or Cancel; RunModal of a report variable: the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Import: Report "RPT RSV Import";
    begin
        Initialize('LeaveOpen', 'Read');
        Import.SetStartKey('T1');
        Import.RunModal();
        Log.Add('confirmed ' + Format(Import.IsConfirmed()));
        VerifyResult('OnOpenPage;read T1;returned;OnQueryClosePage Cancel [T1||true];OnClosePage [T1||true];confirmed No;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Read_OK_VarRunModal_ReportRuns()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads one field, then the handler invokes OK; RunModal of a report variable: the page closes, OnClosePage runs and the report runs.
    var
        Import: Report "RPT RSV Import";
    begin
        Initialize('OK', 'Read');
        Import.SetStartKey('T1');
        Import.RunModal();
        Log.Add('confirmed ' + Format(Import.IsConfirmed()));
        VerifyResult('OnOpenPage;read T1;OnQueryClosePage OK [T1||true];later;OnClosePage [T1||true];returned;OnPreReport;confirmed Yes;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Read_Cancel_VarRunModal_ReportNotRun()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads one field, then the handler invokes Cancel; RunModal of a report variable: the page closes, OnClosePage runs and the report does not run.
    var
        Import: Report "RPT RSV Import";
    begin
        Initialize('Cancel', 'Read');
        Import.SetStartKey('T1');
        Import.RunModal();
        Log.Add('confirmed ' + Format(Import.IsConfirmed()));
        VerifyResult('OnOpenPage;read T1;OnQueryClosePage Cancel [T1||true];OnClosePage [T1||true];returned;confirmed No;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_ReadVariable_LeaveOpen_VarRunModal_ReportNotRun()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads the control over the Boolean variable, then the handler returns without OK or Cancel; RunModal of a report variable: the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Import: Report "RPT RSV Import";
    begin
        Initialize('LeaveOpen', 'ReadVariable');
        Import.SetStartKey('T1');
        Import.RunModal();
        Log.Add('confirmed ' + Format(Import.IsConfirmed()));
        VerifyResult('OnOpenPage;read Yes;returned;OnQueryClosePage Cancel [T1||true];OnClosePage [T1||true];confirmed No;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_ReadVariable_OK_VarRunModal_ReportRuns()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads the control over the Boolean variable, then the handler invokes OK; RunModal of a report variable: the page closes, OnClosePage runs and the report runs.
    var
        Import: Report "RPT RSV Import";
    begin
        Initialize('OK', 'ReadVariable');
        Import.SetStartKey('T1');
        Import.RunModal();
        Log.Add('confirmed ' + Format(Import.IsConfirmed()));
        VerifyResult('OnOpenPage;read Yes;OnQueryClosePage OK [T1||true];later;OnClosePage [T1||true];returned;OnPreReport;confirmed Yes;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_ReadVariable_Cancel_VarRunModal_ReportNotRun()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads the control over the Boolean variable, then the handler invokes Cancel; RunModal of a report variable: the page closes, OnClosePage runs and the report does not run.
    var
        Import: Report "RPT RSV Import";
    begin
        Initialize('Cancel', 'ReadVariable');
        Import.SetStartKey('T1');
        Import.RunModal();
        Log.Add('confirmed ' + Format(Import.IsConfirmed()));
        VerifyResult('OnOpenPage;read Yes;OnQueryClosePage Cancel [T1||true];OnClosePage [T1||true];returned;confirmed No;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Variable_LeaveOpen_VarRunModal_ReportNotRun()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler sets the control over the Boolean variable to false, then the handler returns without OK or Cancel; RunModal of a report variable: the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Import: Report "RPT RSV Import";
    begin
        Initialize('LeaveOpen', 'Variable');
        Import.SetStartKey('T1');
        Import.RunModal();
        Log.Add('confirmed ' + Format(Import.IsConfirmed()));
        VerifyResult('OnOpenPage;set No;returned;OnQueryClosePage Cancel [T1||false];OnClosePage [T1||false];confirmed No;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Variable_OK_VarRunModal_ReportRuns()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler sets the control over the Boolean variable to false, then the handler invokes OK; RunModal of a report variable: the page closes, OnClosePage runs and the report runs.
    var
        Import: Report "RPT RSV Import";
    begin
        Initialize('OK', 'Variable');
        Import.SetStartKey('T1');
        Import.RunModal();
        Log.Add('confirmed ' + Format(Import.IsConfirmed()));
        VerifyResult('OnOpenPage;set No;OnQueryClosePage OK [T1||false];OnClosePage [T1||false];returned;OnPreReport;confirmed Yes;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Variable_Cancel_VarRunModal_ReportNotRun()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler sets the control over the Boolean variable to false, then the handler invokes Cancel; RunModal of a report variable: the page closes, OnClosePage runs and the report does not run.
    var
        Import: Report "RPT RSV Import";
    begin
        Initialize('Cancel', 'Variable');
        Import.SetStartKey('T1');
        Import.RunModal();
        Log.Add('confirmed ' + Format(Import.IsConfirmed()));
        VerifyResult('OnOpenPage;set No;OnQueryClosePage Cancel [T1||false];OnClosePage [T1||false];returned;confirmed No;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Field_LeaveOpen_VarRunModal_ReportNotRun()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler sets a field, then the handler returns without OK or Cancel; RunModal of a report variable: the page closes as with Cancel, OnClosePage runs and the report does not run.
    var
        Import: Report "RPT RSV Import";
    begin
        Initialize('LeaveOpen', 'Field');
        Import.SetStartKey('T1');
        Import.RunModal();
        Log.Add('confirmed ' + Format(Import.IsConfirmed()));
        VerifyResult('OnOpenPage;set typed;returned;OnQueryClosePage Cancel [T1|typed|true];OnClosePage [T1|typed|true];confirmed No;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Field_OK_VarRunModal_ReportRuns()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler sets a field, then the handler invokes OK; RunModal of a report variable: the page closes, OnClosePage runs and the report runs.
    var
        Import: Report "RPT RSV Import";
    begin
        Initialize('OK', 'Field');
        Import.SetStartKey('T1');
        Import.RunModal();
        Log.Add('confirmed ' + Format(Import.IsConfirmed()));
        VerifyResult('OnOpenPage;set typed;OnQueryClosePage OK [T1|typed|true];later;OnClosePage [T1|typed|true];returned;OnPreReport;confirmed Yes;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Field_Cancel_VarRunModal_ReportNotRun()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler sets a field, then the handler invokes Cancel; RunModal of a report variable: the page closes, OnClosePage runs and the report does not run.
    var
        Import: Report "RPT RSV Import";
    begin
        Initialize('Cancel', 'Field');
        Import.SetStartKey('T1');
        Import.RunModal();
        Log.Add('confirmed ' + Format(Import.IsConfirmed()));
        VerifyResult('OnOpenPage;set typed;OnQueryClosePage Cancel [T1|typed|true];OnClosePage [T1|typed|true];returned;confirmed No;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Read_LeaveOpen_Run_ReportNotRun()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads one field, then the handler returns without OK or Cancel; Report.Run: the page closes as with Cancel, OnClosePage runs and the report does not run.
    begin
        Initialize('LeaveOpen', 'Read');
        Report.Run(Report::"RPT RSV Import");
        VerifyResult('OnOpenPage;read D1;returned;OnQueryClosePage Cancel [D1||true];OnClosePage [D1||true];');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Read_OK_Run_ReportRuns()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads one field, then the handler invokes OK; Report.Run: the page closes, OnClosePage runs and the report runs.
    begin
        Initialize('OK', 'Read');
        Report.Run(Report::"RPT RSV Import");
        VerifyResult('OnOpenPage;read D1;OnQueryClosePage OK [D1||true];later;OnClosePage [D1||true];returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Read_Cancel_Run_ReportNotRun()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads one field, then the handler invokes Cancel; Report.Run: the page closes, OnClosePage runs and the report does not run.
    begin
        Initialize('Cancel', 'Read');
        Report.Run(Report::"RPT RSV Import");
        VerifyResult('OnOpenPage;read D1;OnQueryClosePage Cancel [D1||true];OnClosePage [D1||true];returned;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Read_LeaveOpen_RunModal_ReportNotRun()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads one field, then the handler returns without OK or Cancel; Report.RunModal: the page closes as with Cancel, OnClosePage runs and the report does not run.
    begin
        Initialize('LeaveOpen', 'Read');
        Report.RunModal(Report::"RPT RSV Import");
        VerifyResult('OnOpenPage;read D1;returned;OnQueryClosePage Cancel [D1||true];OnClosePage [D1||true];');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Read_OK_RunModal_ReportRuns()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads one field, then the handler invokes OK; Report.RunModal: the page closes, OnClosePage runs and the report runs.
    begin
        Initialize('OK', 'Read');
        Report.RunModal(Report::"RPT RSV Import");
        VerifyResult('OnOpenPage;read D1;OnQueryClosePage OK [D1||true];later;OnClosePage [D1||true];returned;OnPreReport;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Read_Cancel_RunModal_ReportNotRun()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads one field, then the handler invokes Cancel; Report.RunModal: the page closes, OnClosePage runs and the report does not run.
    begin
        Initialize('Cancel', 'Read');
        Report.RunModal(Report::"RPT RSV Import");
        VerifyResult('OnOpenPage;read D1;OnQueryClosePage Cancel [D1||true];OnClosePage [D1||true];returned;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Read_LeaveOpen_RunRequestPage_EmptyText()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads one field, then the handler returns without OK or Cancel; Report.RunRequestPage: the parameters are empty.
    begin
        Initialize('LeaveOpen', 'Read');
        Log.Add('options ' + Options(Report.RunRequestPage(Report::"RPT RSV Import")));
        VerifyResult('OnOpenPage;read D1;returned;OnQueryClosePage Cancel [D1||true];OnClosePage [D1||true];options ;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Read_OK_RunRequestPage_OptionsReturned()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads one field, then the handler invokes OK; Report.RunRequestPage: the parameters hold the variable under its own name.
    begin
        Initialize('OK', 'Read');
        Log.Add('options ' + Options(Report.RunRequestPage(Report::"RPT RSV Import")));
        VerifyResult('OnOpenPage;read D1;OnQueryClosePage OK [D1||true];later;OnClosePage [D1||true];returned;options <Options><Field name="Later">true</Field></Options>;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Read_Cancel_RunRequestPage_EmptyText()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler reads one field, then the handler invokes Cancel; Report.RunRequestPage: the parameters are empty.
    begin
        Initialize('Cancel', 'Read');
        Log.Add('options ' + Options(Report.RunRequestPage(Report::"RPT RSV Import")));
        VerifyResult('OnOpenPage;read D1;OnQueryClosePage Cancel [D1||true];OnClosePage [D1||true];returned;options ;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Variable_LeaveOpen_RunRequestPage_EmptyText()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler sets the control over the Boolean variable to false, then the handler returns without OK or Cancel; Report.RunRequestPage: the parameters are empty.
    begin
        Initialize('LeaveOpen', 'Variable');
        Log.Add('options ' + Options(Report.RunRequestPage(Report::"RPT RSV Import")));
        VerifyResult('OnOpenPage;set No;returned;OnQueryClosePage Cancel [D1||false];OnClosePage [D1||false];options ;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Variable_OK_RunRequestPage_OptionsReturned()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler sets the control over the Boolean variable to false, then the handler invokes OK; Report.RunRequestPage: the parameters hold the variable under its own name.
    begin
        Initialize('OK', 'Variable');
        Log.Add('options ' + Options(Report.RunRequestPage(Report::"RPT RSV Import")));
        VerifyResult('OnOpenPage;set No;OnQueryClosePage OK [D1||false];OnClosePage [D1||false];returned;options <Options><Field name="Later">false</Field></Options>;');
    end;

    [Test]
    [HandlerFunctions('ImportHandler')]
    procedure RequestPageSectionVariable_Import_Variable_Cancel_RunRequestPage_EmptyText()
    // CLAIM: request page with one temporary row and a Boolean variable of the requestpage section, OnQueryClosePage sets no return value; the handler sets the control over the Boolean variable to false, then the handler invokes Cancel; Report.RunRequestPage: the parameters are empty.
    begin
        Initialize('Cancel', 'Variable');
        Log.Add('options ' + Options(Report.RunRequestPage(Report::"RPT RSV Import")));
        VerifyResult('OnOpenPage;set No;OnQueryClosePage Cancel [D1||false];OnClosePage [D1||false];returned;options ;');
    end;

    [RequestPageHandler]
    procedure TempHandler(var RequestPage: TestRequestPage "RPT RSV Types Temp")
    var
        NewDuration: Duration;
        NewFormula: DateFormula;
        NewGuid: Guid;
    begin
        NewDuration := 90000;
        NewGuid := '{aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee}';
        Evaluate(NewFormula, '<1M+2D>');
        case Which of
            1:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.TextCtl.Value());
                    RequestPage.TextCtl.SetValue('Abc');
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.TextCtl.Value());
                end;
            2:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.CodeCtl.Value());
                    RequestPage.CodeCtl.SetValue('abc');
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.CodeCtl.Value());
                end;
            3:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.IntegerCtl.Value());
                    RequestPage.IntegerCtl.SetValue(5);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.IntegerCtl.Value());
                end;
            4:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.BigIntegerCtl.Value());
                    RequestPage.BigIntegerCtl.SetValue(5000000000L);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.BigIntegerCtl.Value());
                end;
            5:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DecimalCtl.Value());
                    RequestPage.DecimalCtl.SetValue(1234.5);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DecimalCtl.Value());
                end;
            6:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.BooleanCtl.Value());
                    RequestPage.BooleanCtl.SetValue(false);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.BooleanCtl.Value());
                end;
            7:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DateCtl.Value());
                    RequestPage.DateCtl.SetValue(20260315D);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DateCtl.Value());
                end;
            8:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.TimeCtl.Value());
                    RequestPage.TimeCtl.SetValue(101500T);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.TimeCtl.Value());
                end;
            9:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DateTimeCtl.Value());
                    RequestPage.DateTimeCtl.SetValue(CreateDateTime(20260315D, 101500T));
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DateTimeCtl.Value());
                end;
            10:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DurationCtl.Value());
                    RequestPage.DurationCtl.SetValue(NewDuration);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DurationCtl.Value());
                end;
            11:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.GuidCtl.Value());
                    RequestPage.GuidCtl.SetValue(NewGuid);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.GuidCtl.Value());
                end;
            12:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DateFormulaCtl.Value());
                    RequestPage.DateFormulaCtl.SetValue(NewFormula);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DateFormulaCtl.Value());
                end;
            13:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.OptionCtl.Value());
                    RequestPage.OptionCtl.SetValue('Beta');
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.OptionCtl.Value());
                end;
            14:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.EnumCtl.Value());
                    RequestPage.EnumCtl.SetValue('Red');
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.EnumCtl.Value());
                end;
        end;
        case Button of
            'OK':
                RequestPage.OK().Invoke();
            'Cancel':
                RequestPage.Cancel().Invoke();
        end;
        Log.Add('returned');
    end;

    [RequestPageHandler]
    procedure DatabaseHandler(var RequestPage: TestRequestPage "RPT RSV Types Database")
    var
        NewDuration: Duration;
        NewFormula: DateFormula;
        NewGuid: Guid;
    begin
        NewDuration := 90000;
        NewGuid := '{aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee}';
        Evaluate(NewFormula, '<1M+2D>');
        case Which of
            1:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.TextCtl.Value());
                    RequestPage.TextCtl.SetValue('Abc');
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.TextCtl.Value());
                end;
            2:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.CodeCtl.Value());
                    RequestPage.CodeCtl.SetValue('abc');
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.CodeCtl.Value());
                end;
            3:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.IntegerCtl.Value());
                    RequestPage.IntegerCtl.SetValue(5);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.IntegerCtl.Value());
                end;
            4:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.BigIntegerCtl.Value());
                    RequestPage.BigIntegerCtl.SetValue(5000000000L);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.BigIntegerCtl.Value());
                end;
            5:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DecimalCtl.Value());
                    RequestPage.DecimalCtl.SetValue(1234.5);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DecimalCtl.Value());
                end;
            6:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.BooleanCtl.Value());
                    RequestPage.BooleanCtl.SetValue(false);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.BooleanCtl.Value());
                end;
            7:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DateCtl.Value());
                    RequestPage.DateCtl.SetValue(20260315D);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DateCtl.Value());
                end;
            8:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.TimeCtl.Value());
                    RequestPage.TimeCtl.SetValue(101500T);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.TimeCtl.Value());
                end;
            9:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DateTimeCtl.Value());
                    RequestPage.DateTimeCtl.SetValue(CreateDateTime(20260315D, 101500T));
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DateTimeCtl.Value());
                end;
            10:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DurationCtl.Value());
                    RequestPage.DurationCtl.SetValue(NewDuration);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DurationCtl.Value());
                end;
            11:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.GuidCtl.Value());
                    RequestPage.GuidCtl.SetValue(NewGuid);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.GuidCtl.Value());
                end;
            12:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DateFormulaCtl.Value());
                    RequestPage.DateFormulaCtl.SetValue(NewFormula);
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.DateFormulaCtl.Value());
                end;
            13:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.OptionCtl.Value());
                    RequestPage.OptionCtl.SetValue('Beta');
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.OptionCtl.Value());
                end;
            14:
                begin
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.EnumCtl.Value());
                    RequestPage.EnumCtl.SetValue('Red');
                    Log.Add('shown ' + RequestPage.KeyCtl.Value() + ' ' + RequestPage.EnumCtl.Value());
                end;
        end;
        case Button of
            'OK':
                RequestPage.OK().Invoke();
            'Cancel':
                RequestPage.Cancel().Invoke();
        end;
        Log.Add('returned');
    end;

    [RequestPageHandler]
    procedure ImportHandler(var RequestPage: TestRequestPage "RPT RSV Import")
    begin
        case Change of
            'Read':
                Log.Add('read ' + RequestPage.KeyCtl.Value());
            'ReadVariable':
                Log.Add('read ' + RequestPage.LaterCtl.Value());
            'Variable':
                begin
                    RequestPage.LaterCtl.SetValue(false);
                    Log.Add('set ' + RequestPage.LaterCtl.Value());
                end;
            'Field':
                begin
                    RequestPage.TextCtl.SetValue('typed');
                    Log.Add('set ' + RequestPage.TextCtl.Value());
                end;
        end;
        case Button of
            'OK':
                RequestPage.OK().Invoke();
            'Cancel':
                RequestPage.Cancel().Invoke();
        end;
        Log.Add('returned');
    end;

    local procedure Initialize(NewButton: Text; NewChange: Text)
    var
        Line: Record "LT Y Line";
        Cleanup: Codeunit ALTFixtureCleanup;
    begin
        Cleanup.Initialize();
        Clear(Observer);
        Log.Reset();
        Button := NewButton;
        Change := NewChange;
        Line.DeleteAll();
        Line.DocNo := 'A';
        Line.Insert();
        Commit();
        ClearLastError();
    end;

    // The part of the parameters text that holds the options.
    local procedure Options(Parameters: Text): Text
    var
        First: Integer;
        Last: Integer;
    begin
        First := StrPos(Parameters, '<Options');
        Last := StrPos(Parameters, '</Options>');
        if (First = 0) or (Last = 0) then
            exit(Parameters);
        exit(CopyStr(Parameters, First, Last + StrLen('</Options>') - First));
    end;

    // The whole trace, then the last error, in one value: a difference shows all of it.
    local procedure VerifyResult(Expected: Text)
    var
        Line: Record "LT Y Line";
    begin
        Observer.Observe('result', Log.Joined() + ' error=' + GetLastErrorCode());
        Line.DeleteAll();
        Commit();
        Observer.Expect('result', Expected + ' error=');
        Observer.Verify();
    end;
}
