// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/attributes/devenv-reporthandler-attribute
// Scope: in-scope
// local object: which report kinds and which ways of running them call a [ReportHandler] is what is under test
// Fixtures used: shared Assert (60021); own tables 95002, 95290 and 95291, reports 95001 to 95005 and 95290 to 95293,
//   codeunits 95280 and 95281; layouts ReportHandlerRun* in _fixtures/layouts
// Probe (al-runner issues 6924 and 8084): a report that is not processing-only, with a Word, an RDLC, an Excel or no
//   layout, or with no request page declared, run with Report.Run, RunModal on a variable and Report.Execute. The
//   handler is called and the run ends there (Execute is asked for Word, RDLC and no layout only): the request page is initialized, and no OnPreReport, data item or
//   OnPostReport trigger runs. The report with no request page
//   declared runs its OnInitReport and then the handler.
// The record argument of the static Report.Run and RunModal (tests from RunDropsTheFilterOfTheRecord on): where the handler takes the run over, the
//   argument's filter does not reach the report, and a record of another table raises no error. A processing-only report
//   run with RequestWindow false is not handed over: the filter applies, and a record of another table raises.
// The other views, marks and RunRequestPage: ReportHandlerRecordView.al.
// BC versions: 27, 28, 29

table 95002 "RHR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

codeunit 95281 "RHR Log"
{
    SingleInstance = true;

    var
        Text: TextBuilder;

    procedure Add(Entry: Text)
    begin
        Text.Append(Entry + ';');
    end;

    procedure Take() Result: Text
    begin
        Result := Text.ToText();
        Text.Clear();
    end;
}

report 95001 "RHR Word"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "RHR Row")
        {
            column(EntryNo; "Entry No.") { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Option; Option) { ApplicationArea = All; }
            }
        }

        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = Word;
            LayoutFile = './_fixtures/layouts/ReportHandlerRunWord.docx';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHR Log";
        Option: Boolean;
}

report 95002 "RHR Rdlc"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "RHR Row")
        {
            column(EntryNo; "Entry No.") { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Option; Option) { ApplicationArea = All; }
            }
        }

        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = RDLC;
            LayoutFile = './_fixtures/layouts/ReportHandlerRunRdlc.rdlc';
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHR Log";
        Option: Boolean;
}

report 95003 "RHR Excel"
{
    UsageCategory = None;
    DefaultRenderingLayout = Main;

    dataset
    {
        dataitem(Row; "RHR Row")
        {
            column(Id; "Entry No.") { }
            column(Number; "Entry No.") { }
            column(Name; "Entry No.") { }
            column(LineNo; "Entry No.") { }
            column(Tot; "Entry No.") { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Option; Option) { ApplicationArea = All; }
            }
        }

        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;
    }

    rendering
    {
        layout(Main)
        {
            Type = Excel;
            LayoutFile = './_fixtures/layouts/ReportHandlerRunExcel.xlsx';
        }
    }

    labels
    {
        LabelA = 'Label A';
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHR Log";
        Option: Boolean;
}

report 95004 "RHR NoLayout"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHR Row")
        {
            column(EntryNo; "Entry No.") { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Option; Option) { ApplicationArea = All; }
            }
        }

        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHR Log";
        Option: Boolean;
}

report 95005 "RHR Undeclared"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHR Row")
        {
            column(EntryNo; "Entry No.") { }

            trigger OnAfterGetRecord()
            begin
                Log.Add('row');
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHR Log";
}

codeunit 95280 "RHR Report Handler Run Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "RHR Log";

    local procedure Start()
    var
        Row: Record "RHR Row";
        Discard: Text;
    begin
        Row.DeleteAll();
        Row."Entry No." := 1;
        Row.Insert();
        // Report.Run and RunModal stop the transaction when the row is still uncommitted.
        Commit();
        Discard := Log.Take();
    end;

    [Test]
    [HandlerFunctions('HandleWord')]
    procedure RunWordCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Run(Report::"RHR Word");
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleWord')]
    procedure RunModalVarWordCallsTheHandlerAndEndsThere()
    var
        Rep: Report "RHR Word";
    begin
        Start();
        Rep.RunModal();
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleWord')]
    procedure ExecuteWordCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Execute(Report::"RHR Word", '');
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleRdlc')]
    procedure RunRdlcCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Run(Report::"RHR Rdlc");
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleRdlc')]
    procedure RunModalVarRdlcCallsTheHandlerAndEndsThere()
    var
        Rep: Report "RHR Rdlc";
    begin
        Start();
        Rep.RunModal();
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleRdlc')]
    procedure ExecuteRdlcCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Execute(Report::"RHR Rdlc", '');
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleExcel')]
    procedure RunExcelCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Run(Report::"RHR Excel");
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleExcel')]
    procedure RunModalVarExcelCallsTheHandlerAndEndsThere()
    var
        Rep: Report "RHR Excel";
    begin
        Start();
        Rep.RunModal();
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleNoLayout')]
    procedure RunNoLayoutCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Run(Report::"RHR NoLayout");
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleNoLayout')]
    procedure RunModalVarNoLayoutCallsTheHandlerAndEndsThere()
    var
        Rep: Report "RHR NoLayout";
    begin
        Start();
        Rep.RunModal();
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleNoLayout')]
    procedure ExecuteNoLayoutCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Execute(Report::"RHR NoLayout", '');
        Assert.AreEqual('init;rp.init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleUndeclared')]
    procedure RunUndeclaredCallsTheHandlerAndEndsThere()
    begin
        Start();
        Report.Run(Report::"RHR Undeclared");
        Assert.AreEqual('init;H;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleUndeclared')]
    procedure RunModalVarUndeclaredCallsTheHandlerAndEndsThere()
    var
        Rep: Report "RHR Undeclared";
    begin
        Start();
        Rep.RunModal();
        Assert.AreEqual('init;H;', Log.Take(), 'what ran');
    end;

    [ReportHandler]
    procedure HandleWord(var Rep: Report "RHR Word")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure HandleRdlc(var Rep: Report "RHR Rdlc")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure HandleExcel(var Rep: Report "RHR Excel")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure HandleNoLayout(var Rep: Report "RHR NoLayout")
    begin
        Log.Add('H');
    end;

    [ReportHandler]
    procedure HandleUndeclared(var Rep: Report "RHR Undeclared")
    begin
        Log.Add('H');
    end;

    // Three rows; Row is filtered to the second one.
    local procedure StartRecords(var Row: Record "RHR Rec Row")
    var
        I: Integer;
        Discard: Text;
    begin
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to 3 do begin
            Row.Id := I;
            Row.Insert();
        end;
        // Report.Run and RunModal stop the transaction when the rows are still uncommitted.
        Commit();
        Row.SetRange(Id, 2);
        Discard := Log.Take();
    end;

    [Test]
    [HandlerFunctions('HandlePage')]
    procedure RunDropsTheFilterOfTheRecord()
    var
        Row: Record "RHR Rec Row";
    begin
        StartRecords(Row);
        Report.Run(Report::"RHR Rec Page", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandlePage')]
    procedure RunModalWithoutWindowDropsTheFilterOfTheRecord()
    var
        Row: Record "RHR Rec Row";
    begin
        StartRecords(Row);
        Report.RunModal(Report::"RHR Rec Page", false, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandlePage')]
    procedure RunModalDropsTheFilterOfAVariantRecord()
    var
        Row: Record "RHR Rec Row";
        V: Variant;
    begin
        StartRecords(Row);
        V := Row;
        Report.RunModal(Report::"RHR Rec Page", true, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandlePage')]
    procedure RunWithoutWindowDropsTheFilterOfAVariantRecordRef()
    var
        Row: Record "RHR Rec Row";
        Ref: RecordRef;
        V: Variant;
    begin
        StartRecords(Row);
        Ref.GetTable(Row);
        V := Ref;
        Report.Run(Report::"RHR Rec Page", false, false, V);
        Assert.AreEqual('init;rp.init;H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandlePage')]
    procedure RunModalTakesARecordOfAnotherTable()
    var
        Row: Record "RHR Rec Row";
        Other: Record "RHR Rec Other";
    begin
        StartRecords(Row);
        Other.Id := 1;
        Report.RunModal(Report::"RHR Rec Page", true, false, Other);
        Assert.AreEqual('init;rp.init;H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandlePage')]
    procedure RunModalWithoutWindowTakesARecordOfAnotherTable()
    var
        Row: Record "RHR Rec Row";
        Other: Record "RHR Rec Other";
    begin
        StartRecords(Row);
        Other.Id := 1;
        Report.RunModal(Report::"RHR Rec Page", false, false, Other);
        Assert.AreEqual('init;rp.init;H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleNoPage')]
    procedure DatasetReportWithoutRequestPageDropsTheFilter()
    var
        Row: Record "RHR Rec Row";
    begin
        StartRecords(Row);
        Report.RunModal(Report::"RHR Rec NoPage", false, false, Row);
        Assert.AreEqual('init;H;pre [];predata [] 3;row 1;row 2;row 3;post;saved;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleProcPage')]
    procedure ProcessingOnlyWithRequestPageDropsTheFilter()
    var
        Row: Record "RHR Rec Row";
    begin
        StartRecords(Row);
        Report.Run(Report::"RHR Rec ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata [] 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleProcPage')]
    procedure ProcessingOnlyWithoutWindowIsNotHandedOverAndKeepsTheFilter()
    var
        Row: Record "RHR Rec Row";
    begin
        StartRecords(Row);
        Report.RunModal(Report::"RHR Rec ProcPage", false, false, Row);
        Assert.AreEqual('init;rp.init;pre [Id: 2];predata [Id: 2] 1;row 2;post;', Log.Take(), 'run without the window');
        // The same report with its window goes to the handler, which also proves the handler was bound.
        Report.RunModal(Report::"RHR Rec ProcPage", true, false, Row);
        Assert.AreEqual('init;rp.init;H;pre [];predata [] 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleProcNoPage')]
    procedure ProcessingOnlyWithoutRequestPageOrWindowKeepsTheFilter()
    var
        Row: Record "RHR Rec Row";
    begin
        StartRecords(Row);
        Report.RunModal(Report::"RHR Rec ProcNoPage", false, false, Row);
        Assert.AreEqual('init;pre [Id: 2];predata [Id: 2] 1;row 2;post;', Log.Take(), 'run without the window');
        Report.RunModal(Report::"RHR Rec ProcNoPage", true, false, Row);
        Assert.AreEqual('init;H;pre [];predata [] 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [Test]
    [HandlerFunctions('HandleProcNoPage')]
    procedure ProcessingOnlyWithoutWindowRejectsARecordOfAnotherTable()
    var
        Row: Record "RHR Rec Row";
        Other: Record "RHR Rec Other";
        Discard: Text;
    begin
        StartRecords(Row);
        Other.Id := 1;
        asserterror Report.RunModal(Report::"RHR Rec ProcNoPage", false, false, Other);
        Assert.ExpectedError('The RHR Rec ProcNoPage report does not have a DataItem that uses the table (Table 95291 RHR Rec Other) specified in the function SetTableView.');
        Discard := Log.Take();
        Report.RunModal(Report::"RHR Rec ProcNoPage", true, false, Other);
        Assert.AreEqual('init;H;pre [];predata [] 3;row 1;row 2;row 3;post;ran;', Log.Take(), 'what ran');
    end;

    [ReportHandler]
    procedure HandlePage(var Rep: Report "RHR Rec Page")
    var
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('saved');
    end;

    [ReportHandler]
    procedure HandleNoPage(var Rep: Report "RHR Rec NoPage")
    var
        Target: Record "RHR Rec Other" temporary;
        OutStr: OutStream;
    begin
        Log.Add('H');
        Target.Data.CreateOutStream(OutStr);
        Rep.SaveAs('', ReportFormat::Xml, OutStr);
        Log.Add('saved');
    end;

    [ReportHandler]
    procedure HandleProcPage(var Rep: Report "RHR Rec ProcPage")
    begin
        Log.Add('H');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Add('ran');
    end;

    [ReportHandler]
    procedure HandleProcNoPage(var Rep: Report "RHR Rec ProcNoPage")
    begin
        Log.Add('H');
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Add('ran');
    end;
}

table 95290 "RHR Rec Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByQty; Qty) { }
    }
}

table 95291 "RHR Rec Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Data; Blob) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

report 95290 "RHR Rec Page"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHR Rec Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata [' + Row.GetFilters() + '] ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHR Log";
}

report 95291 "RHR Rec NoPage"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RHR Rec Row")
        {
            column(Id; Id) { }

            trigger OnPreDataItem()
            begin
                Log.Add('predata [' + Row.GetFilters() + '] ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHR Log";
}

report 95292 "RHR Rec ProcPage"
{
    UsageCategory = None;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "RHR Rec Row")
        {
            trigger OnPreDataItem()
            begin
                Log.Add('predata [' + Row.GetFilters() + '] ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.Add('rp.init');
        end;
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHR Log";
}

report 95293 "RHR Rec ProcNoPage"
{
    UsageCategory = None;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; "RHR Rec Row")
        {
            trigger OnPreDataItem()
            begin
                Log.Add('predata [' + Row.GetFilters() + '] ' + Format(Row.Count()));
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('row ' + Format(Row.Id));
            end;
        }
    }

    trigger OnInitReport()
    begin
        Log.Add('init');
    end;

    trigger OnPreReport()
    begin
        Log.Add('pre [' + Row.GetFilters() + ']');
    end;

    trigger OnPostReport()
    begin
        Log.Add('post');
    end;

    var
        Log: Codeunit "RHR Log";
}
